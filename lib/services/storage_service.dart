import 'package:shared_preferences/shared_preferences.dart';

/// Keys used in SharedPreferences.
class _Keys {
  static const subjects = 'dbs_subjects';
  static const timetable = 'dbs_timetable';
  static const target = 'dbs_target_percentage';
  static const records = 'dbs_attendance_records';
  static const dutyLeaves = 'dbs_duty_leave_records';
}

/// Handles all local read/write to SharedPreferences.
/// All data stays on-device. No internet. No cloud.
class StorageService {
  late final SharedPreferences _prefs;

  /// Must be called once at app startup.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── Subjects ──

  String? loadSubjects() => _prefs.getString(_Keys.subjects);

  Future<void> saveSubjects(String encodedJson) =>
      _prefs.setString(_Keys.subjects, encodedJson);

  // ── Timetable ──

  String? loadTimetable() => _prefs.getString(_Keys.timetable);

  Future<void> saveTimetable(String encodedJson) =>
      _prefs.setString(_Keys.timetable, encodedJson);

  // ── Target Percentage ──

  double loadTarget() => _prefs.getDouble(_Keys.target) ?? 75.0;

  Future<void> saveTarget(double target) =>
      _prefs.setDouble(_Keys.target, target);

  // ── Attendance Records ──

  String? loadRecords() => _prefs.getString(_Keys.records);

  Future<void> saveRecords(String encodedJson) =>
      _prefs.setString(_Keys.records, encodedJson);

  // ── Duty Leave Records ──

  String? loadDutyLeaves() => _prefs.getString(_Keys.dutyLeaves);

  Future<void> saveDutyLeaves(String encodedJson) =>
      _prefs.setString(_Keys.dutyLeaves, encodedJson);

  // ── Reset All ──

  Future<void> clearAll() async {
    await _prefs.remove(_Keys.subjects);
    await _prefs.remove(_Keys.timetable);
    await _prefs.remove(_Keys.target);
    await _prefs.remove(_Keys.records);
    await _prefs.remove(_Keys.dutyLeaves);
  }
}
