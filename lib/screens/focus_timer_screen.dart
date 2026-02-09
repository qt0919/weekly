import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:async';
import '../models/focus_session.dart';
import '../models/day_log.dart';
import '../models/mood.dart';
import '../l10n/app_localizations.dart';
import '../providers/app_providers.dart';
import '../utils/date_utils.dart' as date_utils;

// Provider for active focus session
final activeFocusSessionProvider = StateProvider<FocusSession?>((ref) => null);

// Provider for pause start time
final pauseStartTimeProvider = StateProvider<int?>((ref) => null);

// Provider for today's total focus minutes
final todayTotalFocusProvider = FutureProvider.autoDispose<int>((ref) async {
  final today = date_utils.DateUtils.getTodayString();
  final storage = ref.watch(storageServiceProvider);
  final dayLog = await storage.getDayLogByDate(today);
  return dayLog?.focusMinutes ?? 0;
});

class FocusTimerScreen extends ConsumerStatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  ConsumerState<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends ConsumerState<FocusTimerScreen> {
  Timer? _timer;
  int _elapsedSeconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final session = ref.read(activeFocusSessionProvider);
      if (session != null && session.isRunning && !session.isPaused) {
        setState(() {
          _elapsedSeconds++;
        });
      }
    });
  }

  void _startFocus() {
    final today = date_utils.DateUtils.getTodayString();
    final session = FocusSession.start(today);
    ref.read(activeFocusSessionProvider.notifier).state = session;
    setState(() {
      _elapsedSeconds = 0;
    });
  }

  void _pauseFocus() {
    final session = ref.read(activeFocusSessionProvider);
    if (session != null && !session.isPaused) {
      final now = DateTime.now().millisecondsSinceEpoch;
      ref.read(pauseStartTimeProvider.notifier).state = now;
      ref.read(activeFocusSessionProvider.notifier).state =
          session.copyWith(isPaused: true);
    }
  }

  void _continueFocus() {
    final session = ref.read(activeFocusSessionProvider);
    final pauseStart = ref.read(pauseStartTimeProvider);
    
    if (session != null && session.isPaused && pauseStart != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final pauseDuration = now - pauseStart;
      final totalPausedDuration = (session.pausedDuration ?? 0) + pauseDuration;
      
      ref.read(activeFocusSessionProvider.notifier).state = session.copyWith(
        isPaused: false,
        pausedDuration: totalPausedDuration,
      );
      ref.read(pauseStartTimeProvider.notifier).state = null;
    }
  }

  Future<void> _finishFocus() async {
    final session = ref.read(activeFocusSessionProvider);
    if (session == null) return;

    final l10n = AppLocalizations.of(context);
    
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.translate('confirmFinish')),
        content: Text(l10n.translate('saveThisSession')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.translate('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.translate('save')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    // Complete the session
    final now = DateTime.now().millisecondsSinceEpoch;
    final completedSession = session.copyWith(
      endTime: now,
      isRunning: false,
      isPaused: false,
    );

    // Save to day log
    final storage = ref.read(storageServiceProvider);
    final today = date_utils.DateUtils.getTodayString();
    final existingLog = await storage.getDayLogByDate(today);
    
    final totalMinutes = completedSession.totalMinutes;
    final newFocusMinutes = (existingLog?.focusMinutes ?? 0) + totalMinutes;
    
    final dayLog = existingLog?.copyWith(
      focusMinutes: newFocusMinutes,
    ) ?? DayLog.create(
      date: today,
      focusMinutes: totalMinutes,
      mood: Mood.ok,
      summary: '',
    );

    await ref.read(dayLogControllerProvider.notifier).saveDayLog(dayLog);

    // Clear the session
    ref.read(activeFocusSessionProvider.notifier).state = null;
    ref.read(pauseStartTimeProvider.notifier).state = null;
    setState(() {
      _elapsedSeconds = 0;
    });

    // Invalidate today's total
    ref.invalidate(todayTotalFocusProvider);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.translate('logSaved')),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(activeFocusSessionProvider);
    final todayTotalAsync = ref.watch(todayTotalFocusProvider);
    
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('focusTimer')),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Timer Display
              Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.primaryContainer,
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    _formatTime(_elapsedSeconds),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onPrimaryContainer,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 48),

              // Control Buttons
              if (session == null)
                FilledButton.icon(
                  onPressed: _startFocus,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(l10n.translate('startFocus')),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 16,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                )
              else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!session.isPaused) ...[
                      OutlinedButton.icon(
                        onPressed: _pauseFocus,
                        icon: const Icon(Icons.pause),
                        label: Text(l10n.translate('pause')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      FilledButton.icon(
                        onPressed: _finishFocus,
                        icon: const Icon(Icons.check),
                        label: Text(l10n.translate('finish')),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                          backgroundColor: Colors.green,
                        ),
                      ),
                    ] else ...[
                      FilledButton.icon(
                        onPressed: _continueFocus,
                        icon: const Icon(Icons.play_arrow),
                        label: Text(l10n.translate('continue')),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      OutlinedButton.icon(
                        onPressed: _finishFocus,
                        icon: const Icon(Icons.check),
                        label: Text(l10n.translate('finish')),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                
                if (session.isPaused)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      '⏸️ ${l10n.translate('pause')}',
                      style: TextStyle(
                        fontSize: 16,
                        color: colorScheme.secondary,
                      ),
                    ),
                  ),
              ],

              const SizedBox(height: 48),

              // Today's Total
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.access_time,
                            color: colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.translate('totalFocusToday'),
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      todayTotalAsync.when(
                        data: (totalMinutes) {
                          final hours = totalMinutes ~/ 60;
                          final mins = totalMinutes % 60;
                          return Text(
                            hours > 0
                                ? '${hours}h ${mins}m'
                                : '${mins}m',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          );
                        },
                        loading: () => const CircularProgressIndicator(),
                        error: (error, stackTrace) => const Text('--'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Tips
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      color: colorScheme.secondary,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.translate('focusTimeWillBeAdded'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
