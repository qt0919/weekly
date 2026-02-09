import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/day_log.dart';
import '../models/user_settings.dart';
import '../models/weekly_goal.dart';

/// Draft data structure returned by AI service
class WeekSummaryDraft {
  final int totalFocusMinutes;
  final String aiSummary;
  final String? aiHighlights;
  final String? aiStruggles;
  final String aiNextWeekPlan;

  WeekSummaryDraft({
    required this.totalFocusMinutes,
    required this.aiSummary,
    this.aiHighlights,
    this.aiStruggles,
    required this.aiNextWeekPlan,
  });
}

/// Goal breakdown data structure
class GoalBreakdown {
  final List<String> dailyTasks;
  final String motivationalMessage;

  GoalBreakdown({
    required this.dailyTasks,
    required this.motivationalMessage,
  });
}

/// Abstract AI service interface
abstract class AiService {
  Future<WeekSummaryDraft> generateWeeklySummary({
    required List<DayLog> logs,
    required UserSettings settings,
  });

  Future<GoalBreakdown> breakdownWeeklyGoal({
    required String goalDescription,
  });

  Future<GoalBreakdown> breakdownWeeklyGoalWithHours({
    required String goalDescription,
    required int dailyWorkHours,
  });

  Future<String> generateGoalFeedback({
    required WeeklyGoal goal,
    required List<DayLog> logs,
  });

  Future<String> generateCustomSummary(String prompt);
}

/// Mock implementation of AI service
/// TODO: Replace with real API calls to OpenAI/Claude/etc.
class MockAiService implements AiService {
  @override
  Future<WeekSummaryDraft> generateWeeklySummary({
    required List<DayLog> logs,
    required UserSettings settings,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Check for concerning content first
    final allContent = logs.map((l) => '${l.summary ?? ''} ${l.notes ?? ''}'.toLowerCase()).join(' ');
    final crisisWords = ['suicide', 'kill myself', 'end my life', 'want to die', 'hurt myself', 'self-harm', 'cutting myself'];
    final hasCrisisContent = crisisWords.any((word) => allContent.contains(word));
    
    if (hasCrisisContent) {
      return WeekSummaryDraft(
        totalFocusMinutes: logs.fold<int>(0, (sum, log) => sum + log.focusMinutes),
        aiSummary: 'I noticed you mentioned something important in your logs. Your wellbeing matters more than any productivity goal.',
        aiHighlights: '• You had the courage to write down how you feel\n• That takes strength\n• You are not alone in this',
        aiStruggles: '• Please reach out to someone who can help:\n• Crisis Helpline (US): 988\n• Crisis Text Line: Text HOME to 741741\n• International: findahelpline.com',
        aiNextWeekPlan: '• Talk to someone you trust today\n• Consider reaching out to a counselor or therapist\n• Remember: asking for help is a sign of strength, not weakness',
      );
    }

    // Calculate statistics
    final totalFocusMinutes = logs.fold<int>(
      0,
      (sum, log) => sum + log.focusMinutes,
    );

    final daysWithData = logs.length;
    final daysMetGoal = logs.where(
      (log) => log.focusMinutes >= settings.minDailyFocusMinutes,
    ).length;

    final avgFocusMinutes = daysWithData > 0 
        ? (totalFocusMinutes / daysWithData).round() 
        : 0;

    // Count mood distribution
    final highMoodDays = logs.where((log) => log.mood.name == 'high').length;
    final lowMoodDays = logs.where((log) => log.mood.name == 'low').length;

    // Generate mock summary based on data
    String summary;
    if (daysWithData == 0) {
      summary = 'No data logged this week. Start tracking your focus time and daily work next week.';
    } else {
      final hours = totalFocusMinutes ~/ 60;
      final minutes = totalFocusMinutes % 60;
      final avgHours = avgFocusMinutes ~/ 60;
      final avgMinutes = avgFocusMinutes % 60;
      
      summary = 'This week you logged $daysWithData days of data, with a total focus time of $hours hours $minutes minutes. '
          'Average daily focus: $avgHours hours $avgMinutes minutes. '
          '$daysMetGoal days met your daily goal (${settings.formattedMinDailyFocusTime}).';
    }

    // Generate highlights
    String? highlights;
    if (daysMetGoal > 0) {
      final buffer = StringBuffer();
      buffer.write('• **$daysMetGoal days** met focus time goal\n');
      if (highMoodDays > daysWithData / 2) {
        buffer.write('• **Good mood** maintained ($highMoodDays days)');
      }
      
      // Check for work summaries
      final logsWithSummary = logs.where((log) => 
        log.summary != null && log.summary!.isNotEmpty
      ).toList();
      
      if (logsWithSummary.isNotEmpty) {
        buffer.write('\n• Work completed:\n');
        for (final log in logsWithSummary.take(2)) {
          buffer.write('  - ${log.summary!}\n');
        }
      }
      
      highlights = buffer.toString();
    } else {
      highlights = '• Nothing notable this week';
    }

    // Generate areas to improve - constructive
    String? struggles;
    if (daysMetGoal < daysWithData / 2) {
      struggles = '• **${daysWithData - daysMetGoal} days** below target - you can do better!\n';
      if (lowMoodDays > 0) {
        struggles += '• $lowMoodDays low mood days - be gentle with yourself';
      }
    } else if (lowMoodDays > daysWithData / 3) {
      struggles = '• $lowMoodDays days with low mood - take care of yourself first';
    } else if (daysWithData < 5) {
      struggles = '• Try to log **more consistently** for better insights';
    }

    // Generate next week plan - supportive
    String nextWeekPlan;
    if (daysMetGoal >= daysWithData * 0.7) {
      nextWeekPlan = '• Keep the momentum going!\n'
          '• Challenge yourself with **15-30 min** extra\n'
          '• Share what you are working on';
    } else {
      nextWeekPlan = '• Start small - just **hit your goal tomorrow**\n'
          '• Identify one distraction to remove\n'
          '• Log daily - it helps track progress';
    }

    return WeekSummaryDraft(
      totalFocusMinutes: totalFocusMinutes,
      aiSummary: summary,
      aiHighlights: highlights,
      aiStruggles: struggles,
      aiNextWeekPlan: nextWeekPlan,
    );
  }

  @override
  Future<GoalBreakdown> breakdownWeeklyGoal({
    required String goalDescription,
  }) async {
    return breakdownWeeklyGoalWithHours(
      goalDescription: goalDescription,
      dailyWorkHours: 2,
    );
  }

  @override
  Future<GoalBreakdown> breakdownWeeklyGoalWithHours({
    required String goalDescription,
    required int dailyWorkHours,
  }) async {
    // Simulate AI processing
    await Future.delayed(const Duration(seconds: 2));

    // Adjust task complexity based on daily work hours
    final String timeContext = dailyWorkHours <= 2
        ? '轻量级任务（适合每天 $dailyWorkHours 小时）'
        : dailyWorkHours <= 4
            ? '中等强度任务（每天 $dailyWorkHours 小时）'
            : '高强度任务（每天 $dailyWorkHours 小时投入）';

    // Generate daily tasks based on the goal
    final List<String> dailyTasks = [
      '制定详细计划和准备工作（约 ${(dailyWorkHours * 0.8).toStringAsFixed(1)}h）',
      '开始核心任务的第一部分（${dailyWorkHours}h）',
      '继续推进，完成关键环节（${dailyWorkHours}h）',
      '处理重点难题和优化（${dailyWorkHours}h）',
      '完成主要工作内容（${dailyWorkHours}h）',
      '检查和完善细节（${(dailyWorkHours * 0.9).toStringAsFixed(1)}h）',
      '总结回顾，准备下周（${(dailyWorkHours * 0.7).toStringAsFixed(1)}h）',
    ];

    // Customize based on goal keywords
    if (goalDescription.contains('学习') || goalDescription.contains('study')) {
      dailyTasks[0] = '整理学习资料和制定学习计划（${(dailyWorkHours * 0.8).toStringAsFixed(1)}h）';
      dailyTasks[1] = '学习核心概念和基础知识（${dailyWorkHours}h）';
      dailyTasks[2] = '深入理解，做练习巩固（${dailyWorkHours}h）';
      dailyTasks[3] = '攻克难点，查漏补缺（${dailyWorkHours}h）';
      dailyTasks[4] = '综合练习和实践应用（${dailyWorkHours}h）';
      dailyTasks[5] = '复习总结，整理笔记（${(dailyWorkHours * 0.9).toStringAsFixed(1)}h）';
      dailyTasks[6] = '自测评估，规划下周学习内容（${(dailyWorkHours * 0.7).toStringAsFixed(1)}h）';
    } else if (goalDescription.contains('项目') || goalDescription.contains('开发')) {
      dailyTasks[0] = '项目规划和需求分析（${(dailyWorkHours * 0.8).toStringAsFixed(1)}h）';
      dailyTasks[1] = '搭建基础框架和环境（${dailyWorkHours}h）';
      dailyTasks[2] = '开发核心功能模块（${dailyWorkHours}h）';
      dailyTasks[3] = '功能开发和单元测试（${dailyWorkHours}h）';
      dailyTasks[4] = '集成测试和bug修复（${dailyWorkHours}h）';
      dailyTasks[5] = '优化性能和用户体验（${(dailyWorkHours * 0.9).toStringAsFixed(1)}h）';
      dailyTasks[6] = '文档编写和代码review（${(dailyWorkHours * 0.7).toStringAsFixed(1)}h）';
    } else if (goalDescription.contains('写') || goalDescription.contains('文章')) {
      dailyTasks[0] = '确定主题和收集素材（${(dailyWorkHours * 0.8).toStringAsFixed(1)}h）';
      dailyTasks[1] = '列出大纲和结构（${dailyWorkHours}h）';
      dailyTasks[2] = '完成初稿前半部分（${dailyWorkHours}h）';
      dailyTasks[3] = '完成初稿后半部分（${dailyWorkHours}h）';
      dailyTasks[4] = '修改润色和优化（${dailyWorkHours}h）';
      dailyTasks[5] = '最终校对和完善（${(dailyWorkHours * 0.9).toStringAsFixed(1)}h）';
      dailyTasks[6] = '发布或提交，收集反馈（${(dailyWorkHours * 0.7).toStringAsFixed(1)}h）';
    }

    final motivationalMessage = '💪 很好！我已经将你的目标「$goalDescription」拆分成每日任务。\n\n'
        '📊 $timeContext\n'
        '每天完成一个小任务，一周后你就能实现大目标！记得每天打卡完成进度哦。\n\n'
        '💡 提示：任务可以随时编辑调整，如果提前完成可以添加更多任务！';

    return GoalBreakdown(
      dailyTasks: dailyTasks,
      motivationalMessage: motivationalMessage,
    );
  }

  @override
  Future<String> generateCustomSummary(String prompt) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'Mock AI response to: $prompt';
  }

  @override
  Future<String> generateGoalFeedback({
    required WeeklyGoal goal,
    required List<DayLog> logs,
  }) async {
    // Simulate AI processing
    await Future.delayed(const Duration(seconds: 1));

    final completionRate = goal.completionRate;
    final completedDays = goal.taskCompletionStatus.values.where((v) => v).length;
    
    // Check for concerning content in logs
    final allContent = logs.map((l) => '${l.summary ?? ''} ${l.notes ?? ''}'.toLowerCase()).join(' ');
    final crisisWords = ['suicide', 'kill myself', 'end my life', 'want to die', 'hurt myself', 'self-harm', 'cutting myself'];
    final hasCrisisContent = crisisWords.any((word) => allContent.contains(word));
    
    StringBuffer feedback = StringBuffer();
    
    // If crisis content detected, ONLY show supportive message
    if (hasCrisisContent) {
      feedback.write('**Hey, I want to check in with you.**\n\n');
      feedback.write('I noticed something in your logs, and I want you to know that you matter.\n\n');
      feedback.write('Forget about goals and productivity for now. What matters is YOU.\n\n');
      feedback.write('**Please reach out:**\n');
      feedback.write('• Crisis Helpline (US): Call or text **988**\n');
      feedback.write('• Crisis Text Line: Text **HOME** to **741741**\n');
      feedback.write('• International: **findahelpline.com**\n');
      feedback.write('• Talk to someone you trust - a friend, family member, or counselor\n\n');
      feedback.write('You are not alone. Asking for help is brave. Please take care of yourself.');
      return feedback.toString();
    }
    
    // Normal feedback based on performance
    if (completionRate >= 0.85) {
      // Excellent performance
      feedback.write('**Amazing work!** You completed $completedDays out of 7 days.\n\n');
      feedback.write('Goal: "${goal.goalDescription}"\n\n');
      feedback.write('• You showed **real discipline** this week\n');
      feedback.write('• This is what consistency looks like\n');
      feedback.write('• Be proud of yourself!\n\n');
      feedback.write('**Next week:** Keep this momentum. Maybe even push a bit further.');
    } else if (completionRate >= 0.6) {
      // Good but room for improvement
      feedback.write('**Good progress!** You completed $completedDays out of 7 days.\n\n');
      feedback.write('Goal: "${goal.goalDescription}"\n\n');
      feedback.write('• You are **on track** and building momentum\n');
      feedback.write('• Some days were harder - that is okay\n');
      feedback.write('• Every day you show up counts\n\n');
      feedback.write('**Next week:** Try to hit **one more day**. Small wins add up!');
    } else if (completionRate >= 0.3) {
      // Struggling - supportive but honest
      feedback.write('**Tough week.** You completed $completedDays out of 7 days.\n\n');
      feedback.write('Goal: "${goal.goalDescription}"\n\n');
      feedback.write('• Some weeks are harder than others\n');
      feedback.write('• The important thing is you are still here, tracking\n\n');
      feedback.write('**What might help:**\n');
      feedback.write('1. Is the goal too big? Try smaller daily tasks\n');
      feedback.write('2. What got in the way? Can you remove that blocker?\n');
      feedback.write('3. Pick just ONE thing to focus on tomorrow\n\n');
      feedback.write('You got this. One day at a time.');
    } else {
      // Very low - compassionate
      feedback.write('**Hey.** $completedDays out of 7 days this week.\n\n');
      feedback.write('Goal: "${goal.goalDescription}"\n\n');
      feedback.write('This week did not go as planned, and that is okay.\n\n');
      feedback.write('Life happens. What matters is that you are still here.\n\n');
      feedback.write('**Let us figure this out:**\n');
      feedback.write('1. Is this goal right for you right now?\n');
      feedback.write('2. Is something else taking your energy?\n');
      feedback.write('3. What is the tiniest step you could take tomorrow?\n\n');
      feedback.write('**Tomorrow:** Just do ONE small thing. That is enough.\n');
      feedback.write('You can always start fresh.');
    }

    return feedback.toString();
  }
}

// TODO: Implement real AI service with API calls
// Example structure for future implementation:
// 
// class OpenAiService implements AiService {
//   final String apiKey;
//   final String baseUrl = 'https://api.openai.com/v1';
//   
//   OpenAiService({required this.apiKey});
//   
//   @override
//   Future<WeekSummaryDraft> generateWeeklySummary({
//     required List<DayLog> logs,
//     required UserSettings settings,
//   }) async {
//     // TODO: Build prompt from logs and settings
//     // TODO: Call OpenAI API
//     // TODO: Parse response into WeekSummaryDraft
//     throw UnimplementedError('Real AI service not yet implemented');
//   }
// }

/// Groq AI service implementation using Llama 3.3 70B via HTTP
class GroqService implements AiService {
  final String apiKey;
  final String model = 'llama-3.3-70b-versatile';
  final String baseUrl = 'https://api.groq.com/openai/v1';

  GroqService({required this.apiKey});

  Future<String> _callGroqAPI(String prompt) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat/completions'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'user',
            'content': prompt,
          },
        ],
        'temperature': 0.7,
        'max_tokens': 2000,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] ?? '';
    } else {
      throw Exception('Groq API error: ${response.statusCode} - ${response.body}');
    }
  }

  @override
  Future<WeekSummaryDraft> generateWeeklySummary({
    required List<DayLog> logs,
    required UserSettings settings,
  }) async {
    // Calculate statistics
    final totalFocusMinutes = logs.fold<int>(0, (sum, log) => sum + log.focusMinutes);
    final daysWithData = logs.length;
    final daysMetGoal = logs.where((log) => log.focusMinutes >= settings.minDailyFocusMinutes).length;

    // Collect work summaries from logs
    final workSummaries = logs
        .where((log) => log.summary != null && log.summary!.isNotEmpty)
        .map((log) => '${log.date}: ${log.summary}')
        .toList();

    // Build prompt - STRICT but SAFE coach
    final prompt = StringBuffer();
    
    // First check for concerning content in logs
    final allLogContent = logs.map((l) => '${l.summary ?? ''} ${l.notes ?? ''}'.toLowerCase()).join(' ');
    final crisisWords = ['suicide', 'kill myself', 'end my life', 'want to die', 'hurt myself', 'self-harm', 'cutting myself'];
    final hasCrisisContent = crisisWords.any((word) => allLogContent.contains(word));
    
    // If crisis content detected, return supportive-only response
    if (hasCrisisContent) {
      return WeekSummaryDraft(
        totalFocusMinutes: totalFocusMinutes,
        aiSummary: 'I noticed you mentioned something important in your logs. Your wellbeing matters more than any productivity goal.',
        aiHighlights: '• You had the courage to write down how you feel\n• That takes strength\n• You are not alone in this',
        aiStruggles: '• Please reach out to someone who can help:\n• Crisis Helpline (US): 988\n• Crisis Text Line: Text HOME to 741741\n• International: findahelpline.com',
        aiNextWeekPlan: '• Talk to someone you trust today\n• Consider reaching out to a counselor or therapist\n• Remember: asking for help is a sign of strength, not weakness',
      );
    }
    
    prompt.writeln('You are a supportive productivity coach. Celebrate wins, give constructive feedback.');
    prompt.writeln('\nWEEKLY DATA:');
    prompt.writeln('- Total focus: ${totalFocusMinutes ~/ 60}h ${totalFocusMinutes % 60}min');
    prompt.writeln('- Days logged: $daysWithData/7');
    prompt.writeln('- Days met goal (${settings.minDailyFocusMinutes}min/day): $daysMetGoal');
    prompt.writeln('\nDAILY LOGS:');
    for (var log in logs) {
      prompt.writeln('- ${log.date}: ${log.focusMinutes}min, mood: ${log.mood.name}, work: ${log.summary ?? "nothing logged"}');
    }
    
    prompt.writeln('\nRULES:');
    prompt.writeln('1. NO emojis - use plain text only');
    prompt.writeln('2. Use **bold** for key words and important points');
    prompt.writeln('3. Keep it SHORT - max 2-3 bullet points per section');
    prompt.writeln('4. Be encouraging but honest');
    prompt.writeln('5. Use simple punctuation, no special characters, no censoring');
    prompt.writeln('6. IMPORTANT: Do NOT censor words with asterisks like **** - just write naturally');
    prompt.writeln('7. CRITICAL: You MUST use ||| to separate the 4 sections. No other format.');
    prompt.writeln('');
    prompt.writeln('OUTPUT FORMAT - STRICTLY FOLLOW THIS:');
    prompt.writeln('Your response must be EXACTLY in this format with ||| separators:');
    prompt.writeln('[Summary text here]|||[Wins bullets here]|||[Areas to improve bullets here]|||[Next week bullets here]');
    prompt.writeln('');
    prompt.writeln('SECTION 1 - SUMMARY (before first |||):');
    prompt.writeln('1-2 sentences. State the facts. Acknowledge effort and progress.');
    prompt.writeln('');
    prompt.writeln('SECTION 2 - WINS (between first and second |||):');
    prompt.writeln('• 2-3 bullet points of what they did well');
    prompt.writeln('• Use **bold** for key achievements');
    if (workSummaries.isNotEmpty) {
      prompt.writeln('• They worked on: ${workSummaries.take(3).join("; ")}');
    }
    prompt.writeln('');
    prompt.writeln('SECTION 3 - AREAS TO IMPROVE (between second and third |||):');
    prompt.writeln('• 2-3 bullet points of gentle, constructive feedback');
    prompt.writeln('• Frame as opportunities, not failures');
    prompt.writeln('');
    prompt.writeln('SECTION 4 - NEXT WEEK (after third |||):');
    prompt.writeln('• 2-3 bullet points of actionable next steps');
    if (workSummaries.isEmpty) {
      prompt.writeln('• Encourage them to log work details');
    } else {
      prompt.writeln('• Build on: ${workSummaries.take(2).join("; ")}');
    }
    prompt.writeln('');
    prompt.writeln('EXAMPLE OUTPUT:');
    prompt.writeln('You logged 3 days this week with **4 hours** total focus time.|||• **Consistent logging** on workdays\\n• Made progress on your project|||• Try to log on weekends too\\n• Aim for your daily goal|||• Set a reminder to log daily\\n• Focus on one task at a time');
    prompt.writeln('');
    prompt.writeln('Remember: Use ||| to separate sections. Keep each section under 100 words.');

    try {
      final text = await _callGroqAPI(prompt.toString());
      
      // Parse response - try ||| separator first
      var parts = text.split('|||');
      
      // If ||| didn't work, try other common separators
      if (parts.length < 4) {
        // Try splitting by section headers
        final sectionPattern = RegExp(r'(?:SUMMARY|WINS|AREAS?\s*TO\s*IMPROVE|NEXT\s*WEEK)[:\s]*', caseSensitive: false);
        parts = text.split(sectionPattern).where((s) => s.trim().isNotEmpty).toList();
      }
      
      // If we still don't have 4 parts, try splitting by double newlines
      if (parts.length < 4) {
        parts = text.split(RegExp(r'\n\n+')).where((s) => s.trim().isNotEmpty).toList();
      }
      
      if (parts.length >= 4) {
        return WeekSummaryDraft(
          totalFocusMinutes: totalFocusMinutes,
          aiSummary: parts[0].trim(),
          aiHighlights: parts[1].trim(),
          aiStruggles: parts[2].trim(),
          aiNextWeekPlan: parts[3].trim(),
        );
      }
      
      // If we have 3 parts, use them and generate a simple next week plan
      if (parts.length == 3) {
        return WeekSummaryDraft(
          totalFocusMinutes: totalFocusMinutes,
          aiSummary: parts[0].trim(),
          aiHighlights: parts[1].trim(),
          aiStruggles: parts[2].trim(),
          aiNextWeekPlan: '• Keep building on your progress\n• Log consistently every day',
        );
      }
      
      // If we have 2 parts, split the content
      if (parts.length == 2) {
        return WeekSummaryDraft(
          totalFocusMinutes: totalFocusMinutes,
          aiSummary: parts[0].trim(),
          aiHighlights: parts[1].trim(),
          aiStruggles: '• Continue improving your consistency',
          aiNextWeekPlan: '• Set small daily goals\n• Log your work each day',
        );
      }
      
      // Last resort: use the whole text as summary and generate others based on data
      final hours = totalFocusMinutes ~/ 60;
      final minutes = totalFocusMinutes % 60;
      return WeekSummaryDraft(
        totalFocusMinutes: totalFocusMinutes,
        aiSummary: text.length > 500 ? text.substring(0, 500) : text,
        aiHighlights: daysWithData > 0 
            ? '• Logged **$daysWithData days** this week\n• Total focus: **${hours}h ${minutes}m**\n• Keep it up!'
            : '• You showed up and opened the app\n• That is the first step',
        aiStruggles: daysMetGoal < daysWithData 
            ? '• ${daysWithData - daysMetGoal} days below your goal\n• Try smaller focus sessions'
            : '• Try to log more details about your work\n• This helps track progress',
        aiNextWeekPlan: '• Aim to log every day\n• Write what you worked on\n• Small wins add up!',
      );
    } catch (e) {
      throw Exception('Failed to generate summary: $e');
    }
  }

  @override
  Future<GoalBreakdown> breakdownWeeklyGoal({
    required String goalDescription,
  }) async {
    return breakdownWeeklyGoalWithHours(
      goalDescription: goalDescription,
      dailyWorkHours: 2,
    );
  }

  @override
  Future<GoalBreakdown> breakdownWeeklyGoalWithHours({
    required String goalDescription,
    required int dailyWorkHours,
  }) async {
    // Calculate how many days are left in the current week
    final today = DateTime.now();
    final daysSinceMonday = today.weekday - 1; // 0 = Monday, 6 = Sunday
    final daysRemaining = 7 - daysSinceMonday;
    
    final prompt = '''
You are a productivity coach. Break down this weekly goal into 7 daily tasks, each with 2-3 specific subtasks.

IMPORTANT: Today is ${['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][daysSinceMonday]}, so the first task should be for TODAY.
You have $daysRemaining days remaining in this week (including today).

Goal: $goalDescription
Daily work time available: $dailyWorkHours hours

Requirements:
1. Create exactly 7 daily tasks starting from ${['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'][daysSinceMonday]} and covering every day until Sunday.
2. For days that already passed earlier this week, still provide catch-up guidance (no placeholders) so the user knows what to make up; mark those entries with "Catch-up" in the title.
3. Each day must have a main task title (with time estimate) and 2-3 subtasks.
4. Tasks should be specific, actionable, and progressive.
5. The first $daysRemaining tasks are the ACTIVE tasks that should be detailed and actionable for the remaining days.
6. In the final MOTIVATION message, explicitly mention whether the plan is feasible within $dailyWorkHours h/day and call out any risk.

Format your response as:
TASK1_TITLE::SUBTASK1::SUBTASK2|||TASK2_TITLE::SUBTASK1::SUBTASK2|||...|||MOTIVATION

Where:
- Use "::" to separate the main task title from its subtasks
- Use "|||" to separate each day's full entry (and the final motivation message)
- Example format for one day: "Research and Outline (${(dailyWorkHours * 0.8).toStringAsFixed(1)}h)::Find 3 sources::Create bullet points"
- MOTIVATION is a short, encouraging message (2-3 sentences)
''';

    try {
      final text = await _callGroqAPI(prompt);
      
      final parts = text.split('|||');
      if (parts.length >= 8) {
        return GoalBreakdown(
          dailyTasks: parts.sublist(0, 7).map((t) => t.trim()).toList(),
          motivationalMessage: parts[7].trim(),
        );
      }
      
      // Fallback
      throw Exception('Invalid response format');
    } catch (e) {
      throw Exception('Failed to break down goal: $e');
    }
  }

  @override
  Future<String> generateCustomSummary(String prompt) async {
    return await _callGroqAPI(prompt);
  }

  @override
  Future<String> generateGoalFeedback({
    required WeeklyGoal goal,
    required List<DayLog> logs,
  }) async {
    final completionRate = goal.completionRate;
    final completedDays = goal.taskCompletionStatus.values.where((v) => v).length;
    
    final prompt = '''
You are a productivity coach providing weekly goal feedback.

Goal: ${goal.goalDescription}
Completion rate: ${(completionRate * 100).toInt()}%
Completed days: $completedDays out of 7
Daily work hours goal: ${goal.dailyWorkHours}h

Daily task completion:
${goal.dailyTasks.asMap().entries.map((e) {
      final dayIndex = e.key;
      final task = e.value;
      final date = DateTime.parse(goal.weekStart).add(Duration(days: dayIndex));
      final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      final completed = goal.taskCompletionStatus[dateStr] ?? false;
      return '- Day ${dayIndex + 1}: ${completed ? "✅" : "❌"} $task';
    }).join('\n')}

Provide honest, constructive feedback:
- If completion rate >= 85%: Enthusiastic praise and encouragement to maintain momentum
- If 60-84%: Positive reinforcement with gentle suggestions for improvement
- If 30-59%: Constructive criticism with specific action items
- If < 30%: Direct, honest feedback about lack of execution with wake-up call

Keep feedback personal, motivational, and actionable (200-300 words).
''';

    try {
      return await _callGroqAPI(prompt);
    } catch (e) {
      throw Exception('Failed to generate feedback: $e');
    }
  }
}
