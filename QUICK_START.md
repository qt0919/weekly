# Quick Start Guide - Weekly App

## ✅ Project Status
The Weekly app is **fully implemented** and ready to run!

## 🎯 What's Been Built

### Complete Features
1. ✅ **Onboarding Screen** - Set up daily focus time goal
2. ✅ **Weekly Overview** - Dashboard with current week stats
3. ✅ **Daily Log Screen** - Record focus time, mood, and notes
4. ✅ **Weekly Review Screen** - View AI-generated summaries
5. ✅ **Settings Screen** - Adjust goals and manage data
6. ✅ **Local Database** - SQLite-based persistence
7. ✅ **Mock AI Service** - Statistical summary generation
8. ✅ **Routing** - GoRouter navigation with deep links
9. ✅ **State Management** - Riverpod providers

## 🚀 Run the App

### Option 1: Run on Emulator/Device
```bash
# Start with default device
flutter run

# Or select a specific device
flutter devices
flutter run -d <device-id>
```

### Option 2: Run on Web (for quick testing)
```bash
flutter run -d chrome
```

### Option 3: Build Release Version
```bash
# Android APK
flutter build apk --release

# Android AAB (for Play Store)
flutter build appbundle --release

# iOS (requires Mac)
flutter build ios --release
```

## 📱 First Use Flow

1. **App Launch** → Onboarding Screen
   - Set your daily focus time goal (default: 2 hours)
   - Click "开始使用"

2. **Weekly Overview Screen** (Home)
   - View current week (Monday - Sunday)
   - See total focus time and days meeting goal
   - Tap "今日记录" FAB to log today

3. **Daily Log Screen**
   - Enter hours and minutes of focus time
   - Select mood (😊 开心 / 😐 还行 / 😔 低落)
   - Write what you worked on
   - Add optional notes
   - Save

4. **Generate Weekly Summary**
   - After logging a few days, click "生成本周 AI 总结"
   - Wait ~2 seconds (simulated AI processing)
   - View comprehensive weekly review

5. **Settings**
   - Adjust daily focus time goal
   - Clear all data if needed

## 🎨 App Structure

```
Weekly App
├── Onboarding (first time only)
│   └── Set daily goal → Weekly Overview
│
├── Weekly Overview (Home)
│   ├── Week stats display
│   ├── 7 day cards (tap to edit)
│   ├── FAB: "今日记录" → Daily Log
│   ├── Button: "生成本周 AI 总结" → Weekly Review
│   └── Settings icon → Settings
│
├── Daily Log
│   ├── Focus time input (hours + minutes)
│   ├── Mood selection
│   ├── Summary text
│   └── Notes text (optional)
│
├── Weekly Review
│   ├── Week stats
│   ├── AI Summary sections:
│   │   ├── 本周总结
│   │   ├── 本周亮点
│   │   ├── 本周卡点/困难
│   │   └── 下周计划建议
│   └── "重新生成" button
│
└── Settings
    ├── Adjust daily goal
    ├── App info
    └── Clear all data
```

## 🔧 Development Tips

### Hot Reload
- Press `r` in terminal for hot reload
- Press `R` for hot restart
- Press `q` to quit

### Debug Features
```bash
# Show performance overlay
flutter run --profile

# Enable verbose logging
flutter run -v

# Run tests
flutter test
```

### Database Location
- **Android**: `/data/data/com.example.flutter_weekly/databases/weekly.db`
- **iOS**: `~/Library/Application Support/com.example.flutterWeekly/weekly.db`
- **Desktop**: Similar app data directory

## 🤖 AI Service Integration (TODO)

The app currently uses a **Mock AI Service** that generates summaries based on statistics.

### To integrate real AI:

1. **Edit** `lib/services/ai_service.dart`
2. **Implement** a real AI service class:
```dart
class OpenAiService implements AiService {
  final String apiKey;
  
  OpenAiService({required this.apiKey});
  
  @override
  Future<WeekSummaryDraft> generateWeeklySummary({
    required List<DayLog> logs,
    required UserSettings settings,
  }) async {
    // Build prompt from logs
    final prompt = _buildPrompt(logs, settings);
    
    // Call OpenAI API
    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: json.encode({
        'model': 'gpt-4',
        'messages': [
          {'role': 'system', 'content': 'You are a weekly reflection assistant.'},
          {'role': 'user', 'content': prompt},
        ],
      }),
    );
    
    // Parse and return
    return _parseResponse(response);
  }
}
```

3. **Update** `lib/providers/app_providers.dart`:
```dart
final aiServiceProvider = Provider<AiService>((ref) {
  // Replace with:
  return OpenAiService(apiKey: 'YOUR_API_KEY');
});
```

4. **Important**: Use environment variables or secure storage for API keys!

## 📊 Sample Data

### Test the app with sample data:
1. Add logs for 3-4 days this week
2. Vary focus times (some above goal, some below)
3. Use different moods
4. Add summaries like:
   - "完成了项目核心功能"
   - "学习了新技术栈"
   - "修复了重要 bug"
5. Generate weekly summary to see AI in action

## 🐛 Troubleshooting

### Common Issues

**Database errors**:
```bash
# Clear app data and restart
flutter clean
flutter pub get
flutter run
```

**Build errors**:
```bash
# Update dependencies
flutter pub upgrade

# Regenerate build files
flutter pub get
```

**Hot reload not working**:
- Use hot restart (R) instead
- Check for syntax errors
- Restart IDE

## 📦 Publishing to Play Store

### Preparation
1. Update `pubspec.yaml` version
2. Create keystore for signing
3. Update `android/app/build.gradle` with signing config
4. Generate screenshots (phone + tablet)
5. Prepare store listing materials

### Build AAB
```bash
flutter build appbundle --release
```

### Upload
1. Go to Google Play Console
2. Create new app
3. Upload AAB from `build/app/outputs/bundle/release/`
4. Complete store listing
5. Submit for review

## 🎉 Next Steps

1. ✅ **App is ready to run** - Try it out!
2. 🤖 **Consider AI integration** - Replace mock with real AI
3. 📱 **Test thoroughly** - Try all features
4. 🎨 **Customize** - Adjust colors, texts, features
5. 🚀 **Publish** - Share with users!

## 💡 Ideas for Enhancement

- Add charts/graphs for focus time trends
- Export data as JSON/CSV
- Weekly/monthly comparison views
- Goal streaks and achievements
- Custom themes
- Cloud backup
- Share weekly summaries as images
- Desktop/web versions
- Multi-language support

---

**Happy coding! 🎊**

If you have questions, check the main README.md for detailed documentation.
