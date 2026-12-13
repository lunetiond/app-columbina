class Alarm {
  const Alarm({
    required this.id,
    required this.hour,
    required this.minute,
    this.days = const [],
    this.enabled = true,
    this.soundOn = true,
    this.snoozeOn = false,
    this.snoozeMinutes = 10,
    this.snoozeCount = 2,
  });

  final String id;
  final int hour;
  final int minute;
  final List<int> days;
  final bool enabled;
  final bool soundOn;
  final bool snoozeOn;

  /// Snooze delay in minutes (user picks 5, 10, 15, or 30).
  final int snoozeMinutes;

  /// How many times snooze may ring again (user picks 1, 2, or 3).
  final int snoozeCount;

  /// A saved alarm must repeat on at least one weekday. Drafts without any
  /// day selected can never be saved (and therefore never ring).
  bool get isSavable => days.isNotEmpty;

  Alarm copyWith({
    String? id,
    int? hour,
    int? minute,
    List<int>? days,
    bool? enabled,
    bool? soundOn,
    bool? snoozeOn,
    int? snoozeMinutes,
    int? snoozeCount,
  }) =>
      Alarm(
        id: id ?? this.id,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        days: days ?? this.days,
        enabled: enabled ?? this.enabled,
        soundOn: soundOn ?? this.soundOn,
        snoozeOn: snoozeOn ?? this.snoozeOn,
        snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
        snoozeCount: snoozeCount ?? this.snoozeCount,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'hour': hour,
        'minute': minute,
        'days': days,
        'enabled': enabled,
        'soundOn': soundOn,
        'snoozeOn': snoozeOn,
        'snoozeMinutes': snoozeMinutes,
        'snoozeCount': snoozeCount,
      };

  factory Alarm.fromMap(Map<dynamic, dynamic> map) => Alarm(
        id: map['id'] as String,
        hour: (map['hour'] as num?)?.toInt() ?? 0,
        minute: (map['minute'] as num?)?.toInt() ?? 0,
        days: (map['days'] as List?)?.cast<int>() ?? const [],
        enabled: map['enabled'] as bool? ?? true,
        soundOn: map['soundOn'] as bool? ?? true,
        snoozeOn: map['snoozeOn'] as bool? ?? false,
        snoozeMinutes: (map['snoozeMinutes'] as num?)?.toInt() ?? 10,
        snoozeCount: (map['snoozeCount'] as num?)?.toInt() ?? 2,
      );
}