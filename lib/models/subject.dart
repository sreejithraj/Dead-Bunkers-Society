import 'dart:convert';

class Subject {
  final String id;
  String name;
  int attended;
  int total;
  int dutyLeaves;

  Subject({
    required this.id,
    required this.name,
    this.attended = 0,
    this.total = 0,
    this.dutyLeaves = 0,
  });

  /// Effective attended = attended + dutyLeaves (DL counts as attended).
  int get effectiveAttended => attended + dutyLeaves;

  double get percentage => total > 0 ? (effectiveAttended / total) * 100 : 0;

  /// How many classes can be bunked while staying at/above [target]%.
  int classesCanBunk(double target) {
    if (target <= 0 || percentage < target) return 0;
    final x = ((effectiveAttended * 100 - target * total) / target).floor();
    return x < 0 ? 0 : x;
  }

  /// How many more classes must be attended to reach [target]%.
  int classesNeeded(double target) {
    if (target >= 100 || percentage >= target) return 0;
    final x =
        ((target * total - effectiveAttended * 100) / (100 - target)).ceil();
    return x < 0 ? 0 : x;
  }

  void markPresent() {
    attended++;
    total++;
  }

  void markAbsent() {
    total++;
  }

  void undoPresent() {
    if (attended > 0) attended--;
    if (total > 0) total--;
  }

  void undoAbsent() {
    if (total > 0) total--;
  }

  void addDutyLeave() {
    dutyLeaves++;
  }

  // ── JSON Serialization ──

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'attended': attended,
        'total': total,
        'dutyLeaves': dutyLeaves,
      };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: json['id'] as String,
        name: json['name'] as String,
        attended: json['attended'] as int? ?? 0,
        total: json['total'] as int? ?? 0,
        dutyLeaves: json['dutyLeaves'] as int? ?? 0,
      );

  static String encodeList(List<Subject> subjects) =>
      jsonEncode(subjects.map((s) => s.toJson()).toList());

  static List<Subject> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((item) => Subject.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

/// A record of a single attendance mark on a specific date.
class AttendanceRecord {
  final String subjectId;
  final String subjectName;
  final DateTime date;
  final bool isPresent; // true = present, false = absent

  AttendanceRecord({
    required this.subjectId,
    required this.subjectName,
    required this.date,
    required this.isPresent,
  });

  /// Normalized date key for grouping (yyyy-MM-dd).
  String get dateKey =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
        'subjectId': subjectId,
        'subjectName': subjectName,
        'date': date.toIso8601String(),
        'isPresent': isPresent,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        subjectId: json['subjectId'] as String,
        subjectName: json['subjectName'] as String,
        date: DateTime.parse(json['date'] as String),
        isPresent: json['isPresent'] as bool,
      );

  static String encodeList(List<AttendanceRecord> records) =>
      jsonEncode(records.map((r) => r.toJson()).toList());

  static List<AttendanceRecord> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((item) =>
            AttendanceRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

/// A record of a duty leave taken for a subject.
class DutyLeaveRecord {
  final String id;
  final String subjectId;
  final String subjectName;
  final DateTime date;
  final String reason; // can be empty

  DutyLeaveRecord({
    required this.id,
    required this.subjectId,
    required this.subjectName,
    required this.date,
    this.reason = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'subjectName': subjectName,
        'date': date.toIso8601String(),
        'reason': reason,
      };

  factory DutyLeaveRecord.fromJson(Map<String, dynamic> json) =>
      DutyLeaveRecord(
        id: json['id'] as String,
        subjectId: json['subjectId'] as String,
        subjectName: json['subjectName'] as String,
        date: DateTime.parse(json['date'] as String),
        reason: json['reason'] as String? ?? '',
      );

  static String encodeList(List<DutyLeaveRecord> records) =>
      jsonEncode(records.map((r) => r.toJson()).toList());

  static List<DutyLeaveRecord> decodeList(String jsonStr) {
    final list = jsonDecode(jsonStr) as List;
    return list
        .map((item) =>
            DutyLeaveRecord.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}

/// A single class slot in the timetable.
class TimeSlot {
  String time;
  String subject;

  TimeSlot({required this.time, required this.subject});

  Map<String, dynamic> toJson() => {
        'time': time,
        'subject': subject,
      };

  factory TimeSlot.fromJson(Map<String, dynamic> json) => TimeSlot(
        time: json['time'] as String,
        subject: json['subject'] as String,
      );
}

/// Full weekly timetable: day index (0=Mon) → list of slots.
class Timetable {
  final Map<int, List<TimeSlot>> days;

  Timetable({Map<int, List<TimeSlot>>? days})
      : days = days ?? {for (var i = 0; i < 6; i++) i: <TimeSlot>[]};

  String encode() {
    final map = days.map(
      (key, value) => MapEntry(
        key.toString(),
        value.map((s) => s.toJson()).toList(),
      ),
    );
    return jsonEncode(map);
  }

  factory Timetable.decode(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    final days = <int, List<TimeSlot>>{};
    for (final entry in map.entries) {
      final dayIndex = int.parse(entry.key);
      final slots = (entry.value as List)
          .map((s) => TimeSlot.fromJson(s as Map<String, dynamic>))
          .toList();
      days[dayIndex] = slots;
    }
    for (var i = 0; i < 6; i++) {
      days.putIfAbsent(i, () => <TimeSlot>[]);
    }
    return Timetable(days: days);
  }
}
