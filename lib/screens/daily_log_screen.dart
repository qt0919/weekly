import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/day_log.dart';
import '../models/mood.dart';
import '../providers/app_providers.dart';
import '../utils/date_utils.dart' as date_utils;
import '../l10n/app_localizations.dart';

class DailyLogScreen extends ConsumerStatefulWidget {
  final String date; // YYYY-MM-DD format

  const DailyLogScreen({
    super.key,
    required this.date,
  });

  @override
  ConsumerState<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends ConsumerState<DailyLogScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _hoursController;
  late TextEditingController _minutesController;
  late TextEditingController _summaryController;
  late TextEditingController _notesController;
  
  Mood _selectedMood = Mood.ok;
  DayLog? _existingLog;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _hoursController = TextEditingController();
    _minutesController = TextEditingController();
    _summaryController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    _summaryController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadExistingLog(DayLog? log) {
    if (log != null && _existingLog == null) {
      _existingLog = log;
      final hours = log.focusMinutes ~/ 60;
      final minutes = log.focusMinutes % 60;
      
      setState(() {
        _hoursController.text = hours.toString();
        _minutesController.text = minutes.toString();
        _selectedMood = log.mood;
        _summaryController.text = log.summary ?? '';
        _notesController.text = log.notes ?? '';
      });
    }
  }

  Future<void> _saveDayLog() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final hours = int.tryParse(_hoursController.text) ?? 0;
      final minutes = int.tryParse(_minutesController.text) ?? 0;
      final totalMinutes = hours * 60 + minutes;

      final log = _existingLog?.copyWith(
        focusMinutes: totalMinutes,
        mood: _selectedMood,
        summary: _summaryController.text.isEmpty ? null : _summaryController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      ) ?? DayLog.create(
        date: widget.date,
        focusMinutes: totalMinutes,
        mood: _selectedMood,
        summary: _summaryController.text.isEmpty ? null : _summaryController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      await ref.read(dayLogControllerProvider.notifier).saveDayLog(log);

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.translate('logSaved'))),
        );
        context.pop();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final sectionTitleColor = isDark ? Colors.white : colorScheme.onSurface;
    final cardColor = isDark
        ? Color.alphaBlend(
            Colors.white.withValues(alpha: 0.08),
            colorScheme.surfaceContainerHigh,
          )
        : Colors.white;
    final borderColor = colorScheme.outlineVariant.withValues(alpha: isDark ? 0.4 : 0.15);
    final boxShadow = BoxShadow(
      color: isDark
          ? Colors.black.withValues(alpha: 0.45)
          : colorScheme.shadow.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 12),
    );
    final textFieldFillColor = isDark
        ? Color.alphaBlend(
            Colors.white.withValues(alpha: 0.05),
            colorScheme.surfaceContainerHighest,
          )
        : colorScheme.surface;
    final logAsync = ref.watch(dayLogProvider(widget.date));
    final l10n = AppLocalizations.of(context);
    
    final displayDate = date_utils.DateUtils.parseDate(widget.date);
    final isToday = date_utils.DateUtils.isToday(displayDate);
    
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isToday ? l10n.translate('todayLog') : l10n.translate('dailyLog'),
              style: TextStyle(fontSize: 20, color: isDark ? Colors.white : null, fontWeight: FontWeight.w600),
            ),
            Text(
              date_utils.DateUtils.formatDayLabel(displayDate),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: isDark ? Colors.white.withValues(alpha: 0.75) : null,
              ),
            ),
          ],
        ),
      ),
      body: logAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
        data: (log) {
          _loadExistingLog(log);
          
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.surfaceContainerHighest.withValues(alpha: isDark ? 0.35 : 0.08),
                  Theme.of(context).scaffoldBackgroundColor,
                ],
              ),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                  // Focus time input
                  Text(
                    l10n.translate('focusTime'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: sectionTitleColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderColor),
                      boxShadow: [boxShadow],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Row(
                        children: [
                          // Hours
                          Expanded(
                            child: TextFormField(
                              controller: _hoursController,
                              decoration: _inputDecoration(
                                labelText: l10n.translate('hours'),
                                suffixText: 'h',
                                colorScheme: colorScheme,
                                isDark: isDark,
                                fillColor: textFieldFillColor,
                              ),
                              style: TextStyle(color: sectionTitleColor),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '0-24';
                                }
                                final hours = int.tryParse(value);
                                if (hours == null || hours < 0 || hours > 24) {
                                  return '0-24';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Minutes
                          Expanded(
                            child: TextFormField(
                              controller: _minutesController,
                              decoration: _inputDecoration(
                                labelText: l10n.translate('minutes'),
                                suffixText: 'm',
                                colorScheme: colorScheme,
                                isDark: isDark,
                                fillColor: textFieldFillColor,
                              ),
                              style: TextStyle(color: sectionTitleColor),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '0-59';
                                }
                                final minutes = int.tryParse(value);
                                if (minutes == null || minutes < 0 || minutes > 59) {
                                  return '0-59';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Mood selection
                  Text(
                    l10n.translate('mood'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: sectionTitleColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borderColor),
                      boxShadow: [boxShadow],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Theme(
                        data: theme.copyWith(
                          segmentedButtonTheme: SegmentedButtonThemeData(
                            style: ButtonStyle(
                              backgroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return colorScheme.primary.withValues(alpha: 0.25);
                                }
                                return textFieldFillColor;
                              }),
                              foregroundColor: WidgetStateProperty.resolveWith((states) {
                                if (states.contains(WidgetState.selected)) {
                                  return Colors.white;
                                }
                                return sectionTitleColor;
                              }),
                              side: WidgetStateProperty.all(BorderSide(color: borderColor)),
                              textStyle: WidgetStateProperty.all(
                                const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                        child: SegmentedButton<Mood>(
                          segments: Mood.values.map((mood) {
                            return ButtonSegment<Mood>(
                              value: mood,
                              label: Text('${mood.emoji} ${mood.displayName}'),
                            );
                          }).toList(),
                          selected: {_selectedMood},
                          onSelectionChanged: (Set<Mood> newSelection) {
                            setState(() {
                              _selectedMood = newSelection.first;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Summary
                  Text(
                    l10n.translate('workSummary'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: sectionTitleColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _summaryController,
                    decoration: _inputDecoration(
                      hintText: l10n.translate('workSummaryPlaceholder'),
                      colorScheme: colorScheme,
                      isDark: isDark,
                      fillColor: textFieldFillColor,
                    ),
                    style: TextStyle(color: sectionTitleColor),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),

                  // Notes
                  Text(
                    l10n.translate('notes'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: sectionTitleColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    decoration: _inputDecoration(
                      hintText: l10n.translate('notesPlaceholder'),
                      colorScheme: colorScheme,
                      isDark: isDark,
                      fillColor: textFieldFillColor,
                    ),
                    style: TextStyle(color: sectionTitleColor),
                    maxLines: 6,
                  ),
                  const SizedBox(height: 32),

                  // Save button
                  FilledButton(
                    onPressed: _isLoading ? null : _saveDayLog,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: colorScheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n.translate('save'),
                            style: const TextStyle(fontSize: 16),
                          ),
                  ),
                ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? labelText,
    String? hintText,
    String? suffixText,
    required ColorScheme colorScheme,
    required bool isDark,
    required Color fillColor,
  }) {
    final baseBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(
        color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.5 : 0.25),
      ),
    );
    final labelColor = isDark ? Colors.white : colorScheme.onSurfaceVariant;
    final hintColor = isDark ? Colors.white.withValues(alpha: 0.65) : colorScheme.onSurfaceVariant;

    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      suffixText: suffixText,
      filled: true,
      fillColor: fillColor,
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: baseBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
      ),
      labelStyle: TextStyle(color: labelColor),
      hintStyle: TextStyle(color: hintColor),
      suffixStyle: TextStyle(color: labelColor),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
