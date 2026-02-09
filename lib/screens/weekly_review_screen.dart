import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/week_summary.dart';
import '../providers/app_providers.dart';
import '../utils/date_utils.dart' as date_utils;
import '../l10n/app_localizations.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  final String weekStart; // YYYY-MM-DD format

  const WeeklyReviewScreen({
    super.key,
    required this.weekStart,
  });

  /// Check if user can generate AI summary (rate limit: once per day per week)
  bool _canGenerateSummary(WeekSummary? existingSummary) {
    if (existingSummary == null) return true;
    
    final now = DateTime.now();
    final lastGenerated = DateTime.fromMillisecondsSinceEpoch(existingSummary.generatedAt);
    final hoursSinceLastGeneration = now.difference(lastGenerated).inHours;
    
    // Allow regeneration after 24 hours
    return hoursSinceLastGeneration >= 24;
  }

  String _getTimeUntilNextGeneration(WeekSummary summary) {
    final now = DateTime.now();
    final lastGenerated = DateTime.fromMillisecondsSinceEpoch(summary.generatedAt);
    final nextAllowed = lastGenerated.add(const Duration(hours: 24));
    final remaining = nextAllowed.difference(now);
    
    if (remaining.inHours > 0) {
      return '${remaining.inHours}h ${remaining.inMinutes % 60}m';
    } else if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes}m';
    } else {
      return 'now';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    
    final weekStartDate = date_utils.DateUtils.parseDate(weekStart);
    final weekEndDate = date_utils.DateUtils.getWeekEnd(weekStartDate);
    final weekEnd = date_utils.DateUtils.formatDate(weekEndDate);
    
    final summaryAsync = ref.watch(
      weekSummaryProvider((start: weekStart, end: weekEnd)),
    );
    final logsAsync = ref.watch(
      weekLogsProvider((start: weekStart, end: weekEnd)),
    );
    final settingsAsync = ref.watch(userSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('weeklyReview')),
      ),
      body: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('${l10n.translate('saveFailed')}: $error'),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.translate('close')),
              ),
            ],
          ),
        ),
        data: (summary) {
          if (summary == null) {
            // No summary yet - show generate button
            return _buildEmptyState(context, ref, weekStart, weekEnd, theme, l10n);
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(weekSummaryProvider((start: weekStart, end: weekEnd)));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Week header
                  _buildWeekHeader(
                    weekStartDate,
                    weekEndDate,
                    summary,
                    logsAsync,
                    settingsAsync,
                    theme,
                    l10n,
                  ),
                  const SizedBox(height: 24),

                  // AI Summary sections
                  _buildSummarySection(
                    l10n.translate('summary'),
                    summary.aiSummary,
                    Icons.auto_awesome,
                    theme,
                  ),
                  
                  if (summary.aiHighlights != null)
                    _buildSummarySection(
                      l10n.translate('highlights'),
                      summary.aiHighlights!,
                      Icons.emoji_events,
                      theme,
                    ),
                  
                  if (summary.aiStruggles != null)
                    _buildSummarySection(
                      l10n.translate('struggles'),
                      summary.aiStruggles!,
                      Icons.warning_amber_rounded,
                      theme,
                    ),
                  
                  _buildSummarySection(
                    l10n.translate('nextWeekPlan'),
                    summary.aiNextWeekPlan,
                    Icons.arrow_forward_rounded,
                    theme,
                  ),
                  
                  const SizedBox(height: 24),

                  // Regenerate button with rate limit
                  _canGenerateSummary(summary)
                    ? OutlinedButton.icon(
                        onPressed: () => _regenerateSummary(context, ref, summary),
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.translate('regenerate')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          foregroundColor: theme.colorScheme.primary,
                          side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.9)),
                          backgroundColor: theme.colorScheme.primary.withValues(
                            alpha: theme.brightness == Brightness.dark ? 0.12 : 0.05,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.timer_outlined,
                              size: 18,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${l10n.translate('nextRegenerationIn')} ${_getTimeUntilNextGeneration(summary)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                  
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildWeekHeader(
    DateTime weekStart,
    DateTime weekEnd,
    WeekSummary summary,
    AsyncValue<dynamic> logsAsync,
    AsyncValue<dynamic> settingsAsync,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final gradientColors = isDark
        ? [
            colorScheme.primaryContainer.withValues(alpha: 0.35),
            colorScheme.secondaryContainer.withValues(alpha: 0.25),
          ]
        : [
            colorScheme.primary.withValues(alpha: 0.15),
            colorScheme.surface,
          ];
    final List<BoxShadow> shadow = [
      BoxShadow(
        color: isDark
          ? Colors.black.withValues(alpha: 0.5)
          : colorScheme.shadow.withValues(alpha: 0.12),
        blurRadius: 30,
        offset: const Offset(0, 18),
      ),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: shadow,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              date_utils.DateUtils.formatWeekRange(weekStart, weekEnd),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            
            logsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (error, stackTrace) => const SizedBox.shrink(),
              data: (logs) {
                return settingsAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (error, stackTrace) => const SizedBox.shrink(),
                  data: (settings) {
                    final minMinutes = settings?.minDailyFocusMinutes ?? 120;
                    final daysMetGoal = (logs as List).where(
                      (log) => log.focusMinutes >= minMinutes,
                    ).length;
                    
                    return Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            l10n.translate('totalFocusTime'),
                            summary.formattedTotalFocusTime,
                            Icons.timer_outlined,
                            theme,
                            onDarkGradient: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatItem(
                            l10n.translate('daysMetGoal'),
                            '$daysMetGoal / 7',
                            Icons.check_circle_outline,
                            theme,
                            onDarkGradient: true,
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    ThemeData theme,
    {bool onDarkGradient = false}
  ) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final Color badgeBg = onDarkGradient
      ? Colors.white.withValues(alpha: 0.18)
        : colorScheme.surfaceContainerLow;
    final Color textColor = onDarkGradient
      ? Colors.white
      : (isDark ? Colors.white : colorScheme.onSurface);
    final Color subTextColor = onDarkGradient
      ? Colors.white.withValues(alpha: 0.7)
      : (isDark ? Colors.white.withValues(alpha: 0.75) : colorScheme.onSurfaceVariant);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: onDarkGradient
          ? Colors.white.withValues(alpha: 0.08)
            : Color.alphaBlend(
            Colors.white.withValues(alpha: isDark ? 0.08 : 0.02),
                colorScheme.surface,
              ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: onDarkGradient
              ? Colors.white.withValues(alpha: 0.2)
              : colorScheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.15),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: textColor, size: 18),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: subTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(
    String title,
    String content,
    IconData icon,
    ThemeData theme,
  ) {
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final Color cardColor = isDark
        ? Color.alphaBlend(
            Colors.white.withValues(alpha: 0.12),
            colorScheme.surfaceContainerHigh,
          )
        : Colors.white;
    final Color borderColor = colorScheme.outlineVariant.withValues(
      alpha: isDark ? 0.45 : 0.15,
    );
    final List<BoxShadow> shadow = [
      BoxShadow(
        color: isDark
          ? Colors.black.withValues(alpha: 0.36)
          : colorScheme.shadow.withValues(alpha: 0.08),
        blurRadius: 22,
        offset: const Offset(0, 10),
      ),
    ];
    final borderRadius = BorderRadius.circular(22);
    final Color primaryTextColor = isDark ? Colors.white : colorScheme.onSurface;
    final Color bodyTextColor = isDark ? Colors.white.withValues(alpha: 0.85) : colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: borderRadius,
          border: Border.all(color: borderColor),
          boxShadow: shadow,
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Material(
            color: Colors.transparent,
            child: Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                title: Row(
                  children: [
                    Icon(icon, color: theme.colorScheme.primary),
                    const SizedBox(width: 12),
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: primaryTextColor,
                      ),
                    ),
                  ],
                ),
                initiallyExpanded: true,
                children: [
                  _buildFormattedText(
                    content,
                    theme.textTheme.bodyLarge?.copyWith(
                      height: 1.6,
                      color: bodyTextColor,
                    ) ?? const TextStyle(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Build formatted text with **bold** support
  Widget _buildFormattedText(String text, TextStyle baseStyle) {
    final List<TextSpan> spans = [];
    final RegExp boldPattern = RegExp(r'\*\*(.+?)\*\*');
    
    int lastEnd = 0;
    for (final match in boldPattern.allMatches(text)) {
      // Add text before the match
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: baseStyle,
        ));
      }
      
      // Add bold text
      spans.add(TextSpan(
        text: match.group(1),
        style: baseStyle.copyWith(fontWeight: FontWeight.bold),
      ));
      
      lastEnd = match.end;
    }
    
    // Add remaining text after last match
    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: baseStyle,
      ));
    }
    
    // If no bold patterns found, just return plain text
    if (spans.isEmpty) {
      return Text(text, style: baseStyle);
    }
    
    return RichText(
      text: TextSpan(children: spans),
    );
  }

  Future<void> _regenerateSummary(
    BuildContext context,
    WidgetRef ref,
    WeekSummary existingSummary,
  ) async {
    final l10n = AppLocalizations.of(context);
    
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('regenerate')),
        content: Text(l10n.translate('confirmRegenerate')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.translate('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.translate('confirm')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Show generating dialog
    if (context.mounted) {
      final l10n = AppLocalizations.of(context);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                l10n.translate('aiGeneratingSummary'),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }

    try {
      await ref
          .read(weekSummaryControllerProvider.notifier)
          .regenerateSummary(existingSummary);

      if (context.mounted) {
        final l10n = AppLocalizations.of(context);
        Navigator.of(context).pop(); // Close generating dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.translate('aiGeneratingSummary'))),
        );
        
        // Refresh the data
        ref.invalidate(weekSummaryProvider((
          start: existingSummary.weekStart,
          end: existingSummary.weekEnd,
        )));
      }
    } catch (e) {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context);
        Navigator.of(context).pop(); // Close generating dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.translate('generateFailed')}: $e')),
        );
      }
    }
  }

  Widget _buildEmptyState(
    BuildContext context,
    WidgetRef ref,
    String weekStart,
    String weekEnd,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 80,
              color: theme.colorScheme.primary.withOpacity(0.7),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.translate('weeklyReview'),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.translate('generateAISummary'),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isDark ? Colors.white70 : theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              onPressed: () => _generateSummary(context, ref, weekStart, weekEnd),
              icon: const Icon(Icons.auto_awesome),
              label: Text(l10n.translate('generateAISummary')),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.translate('close')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateSummary(
    BuildContext context,
    WidgetRef ref,
    String weekStart,
    String weekEnd,
  ) async {
    final l10n = AppLocalizations.of(context);
    
    // Show generating dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.translate('aiGeneratingSummary'),
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );

    try {
      await ref
          .read(weekSummaryControllerProvider.notifier)
          .generateSummary(weekStart, weekEnd);

      if (context.mounted) {
        Navigator.of(context).pop(); // Close generating dialog
        
        // Refresh the data
        ref.invalidate(weekSummaryProvider((start: weekStart, end: weekEnd)));
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop(); // Close generating dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.translate('generateFailed')}: $e')),
        );
      }
    }
  }
}
