class UserSettings {
  final int? id;
  final int minDailyFocusMinutes;
  final bool isDarkMode;
  final String languageCode; // 'en' or 'zh'

  UserSettings({
    this.id,
    required this.minDailyFocusMinutes,
    this.isDarkMode = false,
    this.languageCode = 'en',
  });

  // Default settings
  factory UserSettings.defaultSettings() {
    return UserSettings(
      id: 0,
      minDailyFocusMinutes: 120, // 2 hours
      isDarkMode: false,
      languageCode: 'en',
    );
  }

  // Copy with method
  UserSettings copyWith({
    int? id,
    int? minDailyFocusMinutes,
    bool? isDarkMode,
    String? languageCode,
  }) {
    return UserSettings(
      id: id ?? this.id,
      minDailyFocusMinutes: minDailyFocusMinutes ?? this.minDailyFocusMinutes,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      languageCode: languageCode ?? this.languageCode,
    );
  }

  // Convert to Map for database storage
  Map<String, dynamic> toMap() {
    return {
      'id': id ?? 0, // Use 0 as singleton row
      'minDailyFocusMinutes': minDailyFocusMinutes,
      'isDarkMode': isDarkMode ? 1 : 0,
      'languageCode': languageCode,
    };
  }

  // Create from Map (database)
  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      id: map['id'] as int?,
      minDailyFocusMinutes: map['minDailyFocusMinutes'] as int,
      isDarkMode: (map['isDarkMode'] as int?) == 1,
      languageCode: map['languageCode'] as String? ?? 'en',
    );
  }

  // Get formatted min daily focus time (e.g., "2h")
  String get formattedMinDailyFocusTime {
    final hours = minDailyFocusMinutes ~/ 60;
    final minutes = minDailyFocusMinutes % 60;
    
    if (hours == 0) {
      return '${minutes}min';
    } else if (minutes == 0) {
      return '${hours}h';
    } else {
      return '${hours}h ${minutes}min';
    }
  }
}
