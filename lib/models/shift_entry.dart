class ShiftEntry {
  final String id;
  final DateTime date;
  final DateTime start;
  final DateTime end;
  final int breakMinutes;
  final String? note;
  final String? tagId;
  final bool isManual;

  const ShiftEntry({
    required this.id,
    required this.date,
    required this.start,
    required this.end,
    this.breakMinutes = 0,
    this.note,
    this.tagId,
    this.isManual = false,
  });

  Duration get grossDuration => end.difference(start);
  Duration get netDuration => grossDuration - Duration(minutes: breakMinutes);

  ShiftEntry copyWith({
    String? id,
    DateTime? date,
    DateTime? start,
    DateTime? end,
    int? breakMinutes,
    String? note,
    String? tagId,
    bool? isManual,
    bool clearNote = false,
    bool clearTag = false,
  }) {
    return ShiftEntry(
      id: id ?? this.id,
      date: date ?? this.date,
      start: start ?? this.start,
      end: end ?? this.end,
      breakMinutes: breakMinutes ?? this.breakMinutes,
      note: clearNote ? null : (note ?? this.note),
      tagId: clearTag ? null : (tagId ?? this.tagId),
      isManual: isManual ?? this.isManual,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'breakMinutes': breakMinutes,
        'note': note,
        'tagId': tagId,
        'isManual': isManual,
      };

  factory ShiftEntry.fromJson(Map<String, dynamic> json) => ShiftEntry(
        id: json['id'] as String,
        date: DateTime.parse(json['date'] as String),
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        breakMinutes: json['breakMinutes'] as int? ?? 0,
        note: json['note'] as String?,
        tagId: json['tagId'] as String?,
        isManual: json['isManual'] as bool? ?? false,
      );
}

class ActiveSession {
  final DateTime start;
  final String? tagId;
  final bool isPaused;
  final DateTime? pausedAt;
  final int totalPausedMinutes;

  const ActiveSession({
    required this.start,
    this.tagId,
    this.isPaused = false,
    this.pausedAt,
    this.totalPausedMinutes = 0,
  });

  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'tagId': tagId,
        'isPaused': isPaused,
        'pausedAt': pausedAt?.toIso8601String(),
        'totalPausedMinutes': totalPausedMinutes,
      };

  factory ActiveSession.fromJson(Map<String, dynamic> json) => ActiveSession(
        start: DateTime.parse(json['start'] as String),
        tagId: json['tagId'] as String?,
        isPaused: json['isPaused'] as bool? ?? false,
        pausedAt: json['pausedAt'] != null ? DateTime.parse(json['pausedAt'] as String) : null,
        totalPausedMinutes: json['totalPausedMinutes'] as int? ?? 0,
      );

  ActiveSession copyWith({
    DateTime? start,
    String? tagId,
    bool? isPaused,
    DateTime? pausedAt,
    int? totalPausedMinutes,
    bool clearTag = false,
    bool clearPausedAt = false,
  }) {
    return ActiveSession(
      start: start ?? this.start,
      tagId: clearTag ? null : (tagId ?? this.tagId),
      isPaused: isPaused ?? this.isPaused,
      pausedAt: clearPausedAt ? null : (pausedAt ?? this.pausedAt),
      totalPausedMinutes: totalPausedMinutes ?? this.totalPausedMinutes,
    );
  }
}
