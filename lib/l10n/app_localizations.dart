import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      // App
      'appName': 'Weekly',
      'weekly': 'Weekly',
      
      // Onboarding
      'welcomeToWeekly': 'Welcome to Weekly',
      'manageLifeWeekly': 'Manage life in weekly rhythms',
      'setDailyGoal': 'Set Daily Goal',
      'howMuchFocusTime': 'How much focus time do you need per day?',
      'hours': 'hours',
      'minutes': 'minutes',
      'getStarted': 'Get Started',
      'tipCanChangeAnytime': '💡 Tip: You can change this goal anytime in settings',
      
      // Weekly Overview
      'totalFocusTime': 'Total Focus Time',
      'daysMetGoal': 'Days Met Goal',
      'thisWeekRecords': 'This Week Records',
      'notRecorded': 'Not Recorded',
      'todayLog': 'Today\'s Log',
      'today': 'Today',
      'previousWeek': 'Previous Week',
      'nextWeek': 'Next Week',
      'selectWeek': 'Select Week',
      'viewWeeklySummary': 'View Weekly Summary',
      'generateAISummary': 'Generate AI Summary',
      'setWeeklyGoal': 'Set Weekly Goal',
      'letAIBreakdownGoal': 'Let AI break down your big goal into daily tasks',
      'weeklyGoal': 'Weekly Goal',
      'viewFeedback': 'View Feedback',
      'manage': 'Manage',
      'todayTask': 'Today\'s Task',
      'generateWeeklyFeedback': 'Generate Weekly Feedback',
      
      // Goal Setting
      'setThisWeekGoal': 'Set This Week\'s Goal',
      'tellAIWhatToAchieve': 'Tell AI what you want to achieve this week',
      'aiWillBreakdownGoal': 'AI will break down your big goal into daily tasks, helping you accomplish it step by step!',
      'thisWeekGoal': 'This Week\'s Goal',
      'goalPlaceholder': 'For example:\n• Complete core features of company project\n• Learn Flutter and build first app\n• Write a technical blog post\n• Prepare product launch presentation',
      'goalTooShort': 'Goal description too short, please describe in detail what you want to do',
      'enterYourGoal': 'Please enter your goal',
      'tipBeSpecific': 'Tip: Goal should be specific and clear, so AI can better break it down',
      'dailyWorkHours': 'Daily Work Hours',
      'aiWillAdjustDifficulty': 'AI will adjust task difficulty based on your time',
      'hoursPerDay': 'hours/day',
      'letAIBreakdown': 'Let AI Break It Down',
      'aiNeedsTime': '⏰ AI needs a few seconds to think about the best task distribution',
      
      // Goal Detail
      'goalDetails': 'Goal Details',
      'finishAndGetFeedback': 'Finish and Get Feedback',
      'perDay': 'per day',
      'completionProgress': 'Completion Progress',
      'dailyTasks': 'Daily Tasks',
      'clickToEditLongPressToAdd': 'Click task to edit, long press to add sub-tasks',
      'addSubTask': 'Add Sub-Task',
      'feasibilityCheck': 'Feasibility Check',
      'averagePlannedHours': 'Average planned hours',
      'overbookedDays': 'Overbooked days',
      'planLooksGood': 'Plan fits within your available hours.',
      'noHourData': 'No hour estimates detected yet.',
      'catchUp': 'Catch-up',
      'saveToWeeklyReview': 'Save to Weekly Review',
      'aiSummarySaved': 'AI summary saved to Weekly Review',
      'editTask': 'Edit Task',
      'enterTaskContent': 'Enter task content',
      'cancel': 'Cancel',
      'save': 'Save',
      'saved': 'Saved',
      'add': 'Add',
      'finishedEarly': '🎉 Finished Early!',
      'congratsCompletedAll': 'Congratulations! You\'ve completed all tasks for this week.\n\nGenerate AI feedback now?',
      'later': 'Later',
      'generateFeedback': 'Generate Feedback',
      'aiGeneratingFeedback': 'AI is generating feedback...',
      'weeklyFeedback': '📊 Weekly Feedback',
      'close': 'Close',
      'done': 'Done',
      'generateFailed': 'Generation failed',
      
      // Focus Timer
      'focusTimer': 'Focus Timer',
      'startFocus': 'Start Focus',
      'pause': 'Pause',
      'continue': 'Continue',
      'finish': 'Finish',
      'focusSession': 'Focus Session',
      'totalFocusToday': 'Total Focus Today',
      'confirmFinish': 'Confirm Finish',
      'saveThisSession': 'Save this focus session?',
      'focusTimeWillBeAdded': 'Focus time will be added to today\'s log',
      
      // Daily Log
      'dailyLog': 'Daily Log',
      'focusTime': 'Focus Time',
      'mood': 'Mood',
      'high': 'Happy',
      'ok': 'Okay',
      'low': 'Sad',
      'workSummary': 'Work Summary',
      'workSummaryPlaceholder': 'What did you work on today?',
      'notes': 'Notes',
      'notesPlaceholder': 'Any thoughts or reflections?',
      'saveLog': 'Save Log',
      'saveFailed': 'Save failed',
      'logSaved': 'Log saved',
      
      // Settings
      'settings': 'Settings',
      'dailyGoal': 'Daily Goal',
      'setMinimumFocusTime': 'Set your minimum daily focus time',
      'saveSettings': 'Save Settings',
      'settingsSaved': 'Settings saved',
      'appearance': 'Appearance',
      'darkMode': 'Dark Mode',
      'switchTheme': 'Switch app theme',
      'about': 'About',
      'version': 'Version',
      'aboutWeekly': 'About Weekly',
      'termsOfUse': 'Terms of Use',
      'privacyPolicy': 'Privacy Policy',
      'dataManagement': 'Data Management',
      'clearAllData': 'Clear All Data',
      'warningCannotRecover': '⚠️ This will delete all logs and summaries, cannot be recovered',
      'confirmClearData': 'Confirm Clear Data',
      'confirmClearMessage': 'This will permanently delete all log records and AI summaries, cannot be recovered.\n\nAre you sure you want to continue?',
      'confirmClear': 'Confirm Clear',
      'allDataCleared': 'All data cleared',
      'clearFailed': 'Clear failed',
      
      // Weekly Review
      'weeklyReview': 'Weekly Review',
      'summary': 'Summary',
      'highlights': 'What You Did Well',
      'struggles': 'Areas to Improve',
      'nextWeekPlan': 'Next Week',
      'regenerate': 'Regenerate',
      'nextRegenerationIn': 'Next regeneration in',
      'confirmRegenerate': 'Regenerate summary? Previous summary will be overwritten.',
      'aiGeneratingSummary': 'AI is generating weekly summary...',
      
      // Days
      'monday': 'Monday',
      'tuesday': 'Tuesday',
      'wednesday': 'Wednesday',
      'thursday': 'Thursday',
      'friday': 'Friday',
      'saturday': 'Saturday',
      'sunday': 'Sunday',
      'mon': 'Mon',
      'tue': 'Tue',
      'wed': 'Wed',
      'thu': 'Thu',
      'fri': 'Fri',
      'sat': 'Sat',
      'sun': 'Sun',
    },
    'zh': {
      // App
      'appName': 'Weekly',
      'weekly': 'Weekly',
      
      // Onboarding
      'welcomeToWeekly': 'Welcome to Weekly',
      'manageLifeWeekly': '用「一周」为单位管理人生节奏',
      'setDailyGoal': '设定每日目标',
      'howMuchFocusTime': '每天至少需要多少专注时间？',
      'hours': '小时',
      'minutes': '分钟',
      'getStarted': '开始使用',
      'tipCanChangeAnytime': '💡 提示：你可以随时在设置中修改这个目标',
      
      // Weekly Overview
      'totalFocusTime': '总专注时间',
      'daysMetGoal': '达标天数',
      'thisWeekRecords': '本周记录',
      'notRecorded': '暂无记录',
      'todayLog': '今日记录',
      'today': '今天',
      'previousWeek': '上一周',
      'nextWeek': '下一周',
      'selectWeek': '选择周',
      'viewWeeklySummary': '查看本周总结',
      'generateAISummary': '生成本周 AI 总结',
      'setWeeklyGoal': '设定本周目标',
      'letAIBreakdownGoal': '让 AI 帮你把大目标拆分成每日任务',
      'weeklyGoal': '本周目标',
      'viewFeedback': '查看反馈',
      'manage': '管理',
      'todayTask': '今日任务',
      'generateWeeklyFeedback': '生成本周反馈',
      
      // Goal Setting
      'setThisWeekGoal': '设定本周目标',
      'tellAIWhatToAchieve': '告诉 AI 你这周想实现什么',
      'aiWillBreakdownGoal': 'AI 会帮你把大目标拆分成每天的小任务，\n让你一步步完成它！',
      'thisWeekGoal': '本周目标',
      'goalPlaceholder': '例如：\n• 完成公司项目的核心功能开发\n• 学习 Flutter 并做出第一个 App\n• 写一篇技术博客文章\n• 准备产品发布演讲',
      'goalTooShort': '目标描述太短了，请详细描述你想做什么',
      'enterYourGoal': '请输入你的目标',
      'tipBeSpecific': '提示：目标要具体明确，这样 AI 才能更好地帮你拆分任务',
      'dailyWorkHours': '每天工作时长',
      'aiWillAdjustDifficulty': 'AI 会根据你的时间分配任务难度',
      'hoursPerDay': '小时/天',
      'letAIBreakdown': '让 AI 帮我拆分目标',
      'aiNeedsTime': '⏰ AI 需要几秒钟来思考最佳的任务分配',
      
      // Goal Detail
      'goalDetails': '目标详情',
      'finishAndGetFeedback': '完成并获取反馈',
      'perDay': '每天',
      'completionProgress': '完成进度',
      'dailyTasks': '每日任务',
      'clickToEditLongPressToAdd': '点击任务可以编辑，长按可以添加更多子任务',
      'addSubTask': '添加子任务',
      'feasibilityCheck': '可执行性分析',
      'averagePlannedHours': '平均计划时长',
      'overbookedDays': '负荷过高的日期',
      'planLooksGood': '计划在可用时长内，保持节奏。',
      'noHourData': '暂未检测到时长信息。',
      'catchUp': '补做',
      'saveToWeeklyReview': '保存到每周复盘',
      'aiSummarySaved': 'AI 总结已保存到每周复盘',
      'editTask': '编辑任务',
      'enterTaskContent': '输入任务内容',
      'cancel': '取消',
      'save': '保存',
      'saved': '已保存',
      'add': '添加',
      'finishedEarly': '🎉 提前完成！',
      'congratsCompletedAll': '恭喜！你已经完成了本周所有任务。\n\n要现在生成 AI 反馈吗？',
      'later': '稍后',
      'generateFeedback': '生成反馈',
      'aiGeneratingFeedback': 'AI 正在生成反馈...',
      'weeklyFeedback': '📊 本周反馈',
      'close': '关闭',
      'done': '完成',
      'generateFailed': '生成失败',
      
      // Focus Timer
      'focusTimer': '专注计时器',
      'startFocus': '开始专注',
      'pause': '暂停',
      'continue': '继续',
      'finish': '完成',
      'focusSession': '专注时段',
      'totalFocusToday': '今日总专注时间',
      'confirmFinish': '确认完成',
      'saveThisSession': '保存本次专注时段？',
      'focusTimeWillBeAdded': '专注时间将添加到今日日志',
      
      // Daily Log
      'dailyLog': '每日日志',
      'focusTime': '专注时间',
      'mood': '心情',
      'high': '开心',
      'ok': '还好',
      'low': '低落',
      'workSummary': '工作总结',
      'workSummaryPlaceholder': '今天做了什么？',
      'notes': '备注',
      'notesPlaceholder': '有什么想法或反思？',
      'saveLog': '保存日志',
      'saveFailed': '保存失败',
      'logSaved': '日志已保存',
      
      // Settings
      'settings': '设置',
      'dailyGoal': '每日目标',
      'setMinimumFocusTime': '设置你每天需要达到的最少专注时间',
      'saveSettings': '保存设置',
      'settingsSaved': '设置已保存',
      'appearance': '外观',
      'darkMode': '深色模式',
      'switchTheme': '切换应用主题外观',
      'about': '关于',
      'version': '版本',
      'aboutWeekly': '关于 Weekly',
      'termsOfUse': '使用条款',
      'privacyPolicy': '隐私政策',
      'dataManagement': '数据管理',
      'clearAllData': '清空所有数据',
      'warningCannotRecover': '⚠️ 此操作将删除所有日志和总结，且无法恢复',
      'confirmClearData': '确认清空数据',
      'confirmClearMessage': '此操作将永久删除所有日志记录和 AI 总结，且无法恢复。\n\n确定要继续吗？',
      'confirmClear': '确认清空',
      'allDataCleared': '所有数据已清空',
      'clearFailed': '清空失败',
      
      // Weekly Review
      'weeklyReview': '周度回顾',
      'summary': '总结',
      'highlights': '做得好的地方',
      'struggles': '需要改进的地方',
      'nextWeekPlan': '下周计划',
      'regenerate': '重新生成',
      'nextRegenerationIn': '下次可生成时间',
      'confirmRegenerate': '重新生成总结？之前的总结将被覆盖。',
      'aiGeneratingSummary': 'AI 正在生成本周总结...',
      
      // Days
      'monday': '周一',
      'tuesday': '周二',
      'wednesday': '周三',
      'thursday': '周四',
      'friday': '周五',
      'saturday': '周六',
      'sunday': '周日',
      'mon': '一',
      'tue': '二',
      'wed': '三',
      'thu': '四',
      'fri': '五',
      'sat': '六',
      'sun': '日',
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'zh'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
