import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/user_settings.dart';
import '../providers/app_providers.dart';
import '../l10n/app_localizations.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  double? _minDailyHours;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final settingsAsync = ref.watch(userSettingsProvider);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final baseCardColor = isDark ? colorScheme.surfaceContainerHigh : Colors.white;
    final sectionCardColor = isDark ? colorScheme.surfaceContainerHigh : Colors.white;
    final primaryShadow = isDark
      ? Colors.black.withValues(alpha: 0.55)
      : Colors.blueGrey.withValues(alpha: 0.08);
    final secondaryShadow = isDark
      ? Colors.black.withValues(alpha: 0.35)
      : Colors.blueGrey.withValues(alpha: 0.05);

    return Scaffold(
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('${l10n.translate('saveFailed')}: $error'),
        ),
        data: (settings) {
          final currentSettings = settings ?? UserSettings.defaultSettings();
          _minDailyHours ??= currentSettings.minDailyFocusMinutes / 60;

          return CustomScrollView(
            slivers: [
              SliverAppBar.large(
                title: Text(
                  l10n.translate('settings'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              
              SliverPadding(
                padding: const EdgeInsets.all(20.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Daily goal section
                    Text(
                      l10n.translate('dailyGoal'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.translate('setMinimumFocusTime'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: baseCardColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: isDark ? 0.4 : 0.15,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primaryShadow,
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              '${_minDailyHours!.toStringAsFixed(1)} ${l10n.translate('hours')}',
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Center(
                            child: Text(
                              '= ${(_minDailyHours! * 60).round()} ${l10n.translate('minutes')}',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),

                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: colorScheme.primary,
                              inactiveTrackColor: colorScheme.primary.withValues(alpha: isDark ? 0.08 : 0.15),
                              thumbColor: colorScheme.primary,
                              overlayColor: colorScheme.primary.withValues(alpha: 0.12),
                              trackHeight: 6,
                              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                            ),
                            child: Slider(
                              value: _minDailyHours!,
                              min: 0.5,
                              max: 8.0,
                              divisions: 15,
                              label: _minDailyHours!.toStringAsFixed(1),
                              onChanged: (value) {
                                setState(() {
                                  _minDailyHours = value;
                                });
                              },
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '0.5h',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  '8h',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed:
                          _isLoading ? null : () => _saveSettings(currentSettings),
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              l10n.translate('saveSettings'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),

                    const SizedBox(height: 40),

                    // Appearance section
                    Text(
                      l10n.translate('appearance'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      decoration: BoxDecoration(
                        color: sectionCardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: isDark ? 0.35 : 0.15,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: secondaryShadow,
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: Text(
                              l10n.translate('darkMode'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              l10n.translate('switchTheme'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            secondary: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                currentSettings.isDarkMode
                                    ? Icons.dark_mode
                                    : Icons.light_mode,
                                color: colorScheme.primary,
                              ),
                            ),
                            value: currentSettings.isDarkMode,
                            onChanged: (value) => _toggleDarkMode(currentSettings, value),
                          ),
                          Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.language, color: colorScheme.primary),
                            ),
                            title: Text(
                              l10n.translate('about'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              currentSettings.languageCode == 'zh' 
                                  ? '简体中文' 
                                  : 'English',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                            onTap: () => _showLanguagePicker(currentSettings),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // About section
                    Text(
                      l10n.translate('about'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 16),

                    Container(
                      decoration: BoxDecoration(
                        color: sectionCardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: colorScheme.outlineVariant.withValues(
                            alpha: isDark ? 0.35 : 0.15,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: secondaryShadow,
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.info_outline, color: colorScheme.onSurfaceVariant),
                            ),
                            title: Text(
                              l10n.translate('version'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            trailing: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '1.0.0',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                          Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.article_outlined, color: colorScheme.onSurfaceVariant),
                            ),
                            title: Text(
                              l10n.translate('termsOfUse'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                            onTap: () => context.push('/terms'),
                          ),
                          Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.privacy_tip_outlined, color: colorScheme.onSurfaceVariant),
                            ),
                            title: Text(
                              l10n.translate('privacyPolicy'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                            onTap: () => context.push('/privacy'),
                          ),
                          Divider(height: 1, color: colorScheme.outlineVariant.withValues(alpha: 0.3)),
                          ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.description_outlined, color: colorScheme.onSurfaceVariant),
                            ),
                            title: Text(
                              l10n.translate('aboutWeekly'),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            subtitle: Text(
                              l10n.translate('manageLifeWeekly'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Danger zone
                    Text(
                      l10n.translate('dataManagement'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.error,
                      ),
                    ),
                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: _confirmClearData,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.translate('clearAllData')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: colorScheme.error,
                        side: BorderSide(color: colorScheme.error),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        l10n.translate('warningCannotRecover'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.error.withValues(alpha: 0.7),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _saveSettings(UserSettings currentSettings) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final newMinutes = (_minDailyHours! * 60).round();
      final newSettings = currentSettings.copyWith(
        minDailyFocusMinutes: newMinutes,
      );

      await ref.read(settingsControllerProvider.notifier).saveSettings(newSettings);

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.translate('settingsSaved'))),
        );
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.translate('saveFailed')}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleDarkMode(UserSettings currentSettings, bool value) async {
    final newSettings = currentSettings.copyWith(isDarkMode: value);
    await ref.read(settingsControllerProvider.notifier).saveSettings(newSettings);
  }

  Future<void> _confirmClearData() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('confirmClearData')),
        content: Text(l10n.translate('confirmClearMessage')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.translate('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(l10n.translate('confirmClear')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _clearAllData();
    }
  }

  Future<void> _showLanguagePicker(UserSettings currentSettings) async {
    final l10n = AppLocalizations.of(context);
    final selectedLanguage = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('about')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('简体中文'),
              value: 'zh',
              groupValue: currentSettings.languageCode,
              onChanged: (value) => Navigator.of(context).pop(value),
            ),
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: currentSettings.languageCode,
              onChanged: (value) => Navigator.of(context).pop(value),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.translate('cancel')),
          ),
        ],
      ),
    );

    if (selectedLanguage != null && selectedLanguage != currentSettings.languageCode) {
      await _changeLanguage(currentSettings, selectedLanguage);
    }
  }

  Future<void> _changeLanguage(UserSettings currentSettings, String languageCode) async {
    try {
      final newSettings = currentSettings.copyWith(languageCode: languageCode);
      await ref.read(settingsControllerProvider.notifier).saveSettings(newSettings);
      
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.translate('settingsSaved')),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to change language: $e')),
        );
      }
    }
  }

  Future<void> _clearAllData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final storage = ref.read(storageServiceProvider);
      await storage.clearAllData();

      // Invalidate ALL data providers to clear cached data
      // Current week providers
      ref.invalidate(currentWeekLogsProvider);
      ref.invalidate(currentWeekSummaryProvider);
      ref.invalidate(currentWeeklyGoalProvider);
      
      // Get current week dates to invalidate family providers
      final now = DateTime.now();
      final weekday = now.weekday;
      final monday = now.subtract(Duration(days: weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      
      String formatDate(DateTime d) =>
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      
      final weekStart = formatDate(monday);
      final weekEnd = formatDate(sunday);
      
      // Invalidate family providers for current week
      ref.invalidate(weekLogsProvider((start: weekStart, end: weekEnd)));
      ref.invalidate(weekSummaryProvider((start: weekStart, end: weekEnd)));
      ref.invalidate(weeklyGoalProvider((start: weekStart, end: weekEnd)));
      
      // Invalidate day log providers for each day of current week
      for (int i = 0; i < 7; i++) {
        final date = formatDate(monday.add(Duration(days: i)));
        ref.invalidate(dayLogProvider(date));
      }
      
      // Also invalidate today's date specifically
      ref.invalidate(dayLogProvider(formatDate(now)));

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.translate('allDataCleared'))),
        );
        
        // Navigate back to weekly overview to refresh UI
        context.go('/weekly');
      }
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.translate('clearFailed')}: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
