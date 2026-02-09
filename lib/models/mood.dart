enum Mood {
  high,
  ok,
  low;

  String get displayName {
    switch (this) {
      case Mood.high:
        return 'Happy';
      case Mood.ok:
        return 'Okay';
      case Mood.low:
        return 'Low';
    }
  }

  String get emoji {
    switch (this) {
      case Mood.high:
        return '😊';
      case Mood.ok:
        return '😐';
      case Mood.low:
        return '😔';
    }
  }

  static Mood fromString(String value) {
    return Mood.values.firstWhere(
      (m) => m.name == value,
      orElse: () => Mood.ok,
    );
  }
}
