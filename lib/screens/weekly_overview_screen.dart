import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/app_providers.dart';
import '../l10n/app_localizations.dart';
import '../models/day_log.dart';
import '../utils/date_utils.dart' as date_utils;

class WeeklyOverviewScreen extends ConsumerStatefulWidget {
  const WeeklyOverviewScreen({super.key});

  @override
  ConsumerState<WeeklyOverviewScreen> createState() => _WeeklyOverviewScreenState();
}

class _WeeklyOverviewScreenState extends ConsumerState<WeeklyOverviewScreen> {
  late String _selectedWeekStart;
  late String _selectedWeekEnd;

  @override
  void initState() {
    super.initState();
    _selectedWeekStart = date_utils.DateUtils.getCurrentWeekStart();
    _selectedWeekEnd = date_utils.DateUtils.getCurrentWeekEnd();
  }

  bool get _isCurrentWeek => _selectedWeekStart == date_utils.DateUtils.getCurrentWeekStart();

  void _goToPreviousWeek() {
    final currentStart = date_utils.DateUtils.parseDate(_selectedWeekStart);
    final newStart = currentStart.subtract(const Duration(days: 7));
    setState(() {
      _selectedWeekStart = date_utils.DateUtils.formatDate(newStart);
      _selectedWeekEnd = date_utils.DateUtils.getWeekEndString(newStart);
    });
  }

  void _goToNextWeek() {
    final currentStart = date_utils.DateUtils.parseDate(_selectedWeekStart);
    final newStart = currentStart.add(const Duration(days: 7));
    setState(() {
      _selectedWeekStart = date_utils.DateUtils.formatDate(newStart);
      _selectedWeekEnd = date_utils.DateUtils.getWeekEndString(newStart);
    });
  }

  void _goToCurrentWeek() {
    setState(() {
      _selectedWeekStart = date_utils.DateUtils.getCurrentWeekStart();
      _selectedWeekEnd = date_utils.DateUtils.getCurrentWeekEnd();
    });
  }

  Future<void> _pickDate(BuildContext context) async {
    final currentWeekStart = date_utils.DateUtils.parseDate(_selectedWeekStart);
    
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: currentWeekStart,
      firstDate: DateTime(2020, 1, 1),
      lastDate: DateTime.now(),
      helpText: AppLocalizations.of(context).translate('selectWeek'),
    );
    
    if (pickedDate != null) {
      // Get the Monday of the week containing the picked date
      final weekStart = date_utils.DateUtils.getWeekStart(pickedDate);
      setState(() {
        _selectedWeekStart = date_utils.DateUtils.formatDate(weekStart);
        _selectedWeekEnd = date_utils.DateUtils.getWeekEndString(weekStart);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final logsAsync = ref.watch(weekLogsProvider((start: _selectedWeekStart, end: _selectedWeekEnd)));
    final settingsAsync = ref.watch(userSettingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.translate('weekly')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.push('/settings'),
            tooltip: l10n.translate('settings'),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildWeekSelector(theme, l10n),
          Expanded(
            child: logsAsync.when(
              data: (logs) => settingsAsync.when(
                data: (settings) => _buildContent(
                  context,
                  logs,
                  settings?.minDailyFocusMinutes ?? 120,
                  theme,
                  l10n,
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(child: Text('Error: $e')),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/day/${date_utils.DateUtils.getTodayString()}'),
        icon: const Icon(Icons.edit),
        label: Text(l10n.translate('todayLog')),
      ),
    );
  }

  Widget _buildWeekSelector(ThemeData theme, AppLocalizations l10n) {
    final weekStart = date_utils.DateUtils.parseDate(_selectedWeekStart);
    final weekEnd = date_utils.DateUtils.parseDate(_selectedWeekEnd);
    final dateFormat = '${weekStart.month}/${weekStart.day} - ${weekEnd.month}/${weekEnd.day}';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: _goToPreviousWeek,
            tooltip: l10n.translate('previousWeek'),
          ),
          Expanded(
            child: InkWell(
              onTap: () => _pickDate(context),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_month,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dateFormat,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: _isCurrentWeek ? null : _goToNextWeek,
            tooltip: l10n.translate('nextWeek'),
          ),
          if (!_isCurrentWeek)
            IconButton(
              icon: const Icon(Icons.today),
              onPressed: _goToCurrentWeek,
              tooltip: l10n.translate('today'),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<DayLog> logs,
    int minMinutes,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    if (logs.isEmpty) {
      return _buildEmptyState(context, theme, l10n);
    }

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(weekLogsProvider((start: _selectedWeekStart, end: _selectedWeekEnd)));
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildWeekStats(logs, minMinutes, theme, l10n),
          const SizedBox(height: 16),
          _buildDailyLogsList(context, logs, theme, l10n),
          const SizedBox(height: 16),
          _buildWeeklyReviewButton(context, theme, l10n, logs),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.edit_calendar,
              size: 80,
              color: theme.colorScheme.primary.withOpacity(0.5),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.translate('thisWeekRecords'),
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.translate('notRecorded'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => context.push('/day/${date_utils.DateUtils.getTodayString()}'),
              icon: const Icon(Icons.add),
              label: Text(l10n.translate('todayLog')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekStats(
    List<DayLog> logs,
    int minMinutes,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final totalDays = logs.length;
    final totalFocusMinutes = logs.fold<int>(0, (sum, log) => sum + log.focusMinutes);
    final daysMetGoal = logs.where((log) => log.focusMinutes >= minMinutes).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.translate('thisWeekRecords'),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  theme,
                  Icons.calendar_today,
                  '$totalDays',
                  l10n.translate('today'),
                ),
                _buildStatItem(
                  theme,
                  Icons.timer,
                  _formatMinutes(totalFocusMinutes),
                  l10n.translate('totalFocusTime'),
                ),
                _buildStatItem(
                  theme,
                  Icons.check_circle,
                  '$daysMetGoal',
                  l10n.translate('daysMetGoal'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatMinutes(int minutes) {
    final hours = minutes ~/ 60;
    final mins = minutes % 60;
    if (hours == 0) return '${mins}m';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}m';
  }

  Widget _buildStatItem(
    ThemeData theme,
    IconData icon,
    String value,
    String label,
  ) {
    final isDark = theme.brightness == Brightness.dark;
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: isDark ? Colors.white70 : theme.colorScheme.onSurface.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  Widget _buildDailyLogsList(
    BuildContext context,
    List<DayLog> logs,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final sortedLogs = List<DayLog>.from(logs)
      ..sort((a, b) => b.date.compareTo(a.date));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...sortedLogs.map((log) => _buildDayLogCard(context, log, theme, l10n)),
      ],
    );
  }

  Widget _buildDayLogCard(
    BuildContext context,
    DayLog log,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final logDate = date_utils.DateUtils.parseDate(log.date);
    final dayNames = [
      l10n.translate('mon'),
      l10n.translate('tue'),
      l10n.translate('wed'),
      l10n.translate('thu'),
      l10n.translate('fri'),
      l10n.translate('sat'),
      l10n.translate('sun'),
    ];
    final dayName = dayNames[logDate.weekday - 1];
    final dateStr = '${logDate.month}/${logDate.day}';
    final isToday = date_utils.DateUtils.isToday(logDate);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: () => context.push('/day/${log.date}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isToday
                      ? theme.colorScheme.primary
                      : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    dayName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isToday
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          dateStr,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        if (isToday) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              l10n.translate('today'),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      log.summary ?? l10n.translate('notRecorded'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.brightness == Brightness.dark
                            ? Colors.white70
                            : theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    log.mood.emoji,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.timer,
                    size: 16,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    log.formattedFocusTime,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? Colors.white
                          : theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: theme.brightness == Brightness.dark
                    ? Colors.white54
                    : theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyReviewButton(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    List<DayLog> logs,
  ) {
    return Card(
      child: InkWell(
        onTap: logs.isEmpty
            ? null
            : () => context.push('/review/$_selectedWeekStart'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.auto_awesome,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.translate('weeklyReview'),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.translate('generateAISummary'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.brightness == Brightness.dark
                            ? Colors.white70
                            : theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: logs.isEmpty
                    ? (theme.brightness == Brightness.dark ? Colors.white30 : theme.colorScheme.onSurface.withOpacity(0.3))
                    : (theme.brightness == Brightness.dark ? Colors.white54 : theme.colorScheme.onSurface.withOpacity(0.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
