import 'package:flutter/foundation.dart';
import '../models/subject.dart';
import '../services/storage_service.dart';

/// Manages all attendance state and persists to local storage.
class AttendanceProvider extends ChangeNotifier {
  final StorageService _storage;

  List<Subject> _subjects = [];
  List<AttendanceRecord> _records = [];
  List<DutyLeaveRecord> _dutyLeaveRecords = [];
  double _targetPercentage = 75.0;

  /// Last action for undo support.
  _UndoAction? _lastAction;

  AttendanceProvider(this._storage);

  // ── Getters ──

  List<Subject> get subjects => _subjects;
  List<AttendanceRecord> get records => _records;
  List<DutyLeaveRecord> get dutyLeaveRecords => _dutyLeaveRecords;
  double get targetPercentage => _targetPercentage;
  bool get canUndo => _lastAction != null;

  int get totalPresent => _subjects.fold(0, (sum, s) => sum + s.attended);
  int get totalClasses => _subjects.fold(0, (sum, s) => sum + s.total);
  int get totalDutyLeaves => _subjects.fold(0, (sum, s) => sum + s.dutyLeaves);

  /// Effective attended for overall = totalPresent + totalDutyLeaves.
  int get totalEffectiveAttended => totalPresent + totalDutyLeaves;

  double get overallPercentage =>
      totalClasses > 0 ? (totalEffectiveAttended / totalClasses) * 100 : 0;

  /// Get records for a specific month.
  List<AttendanceRecord> recordsForMonth(int year, int month) {
    return _records
        .where((r) => r.date.year == year && r.date.month == month)
        .toList();
  }

  /// Check what happened on a specific day.
  /// Returns: null = nothing, true = has present, false = has absent.
  /// Use both to check for mixed days.
  bool hasPresentOnDay(DateTime day) {
    return _records.any((r) =>
        r.date.year == day.year &&
        r.date.month == day.month &&
        r.date.day == day.day &&
        r.isPresent);
  }

  bool hasAbsentOnDay(DateTime day) {
    return _records.any((r) =>
        r.date.year == day.year &&
        r.date.month == day.month &&
        r.date.day == day.day &&
        !r.isPresent);
  }

  /// Get all records for a specific day (for detail view).
  List<AttendanceRecord> recordsForDay(DateTime day) {
    return _records
        .where((r) =>
            r.date.year == day.year &&
            r.date.month == day.month &&
            r.date.day == day.day)
        .toList();
  }

  // ── Initialization ──

  Future<void> init() async {
    _targetPercentage = _storage.loadTarget();

    final savedSubjects = _storage.loadSubjects();
    if (savedSubjects != null) {
      _subjects = Subject.decodeList(savedSubjects);
    }
    // No default subjects — start empty on fresh install.

    final savedRecords = _storage.loadRecords();
    if (savedRecords != null) {
      _records = AttendanceRecord.decodeList(savedRecords);
    }

    final savedDutyLeaves = _storage.loadDutyLeaves();
    if (savedDutyLeaves != null) {
      _dutyLeaveRecords = DutyLeaveRecord.decodeList(savedDutyLeaves);
    }

    notifyListeners();
  }

  // ── Attendance Actions ──

  void markPresent(String subjectId) {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.markPresent();

    final record = AttendanceRecord(
      subjectId: subjectId,
      subjectName: subject.name,
      date: DateTime.now(),
      isPresent: true,
    );
    _records.add(record);

    _lastAction = _UndoAction(
      subjectId: subjectId,
      isPresent: true,
      record: record,
    );

    _saveAll();
    notifyListeners();
  }

  void markAbsent(String subjectId) {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.markAbsent();

    final record = AttendanceRecord(
      subjectId: subjectId,
      subjectName: subject.name,
      date: DateTime.now(),
      isPresent: false,
    );
    _records.add(record);

    _lastAction = _UndoAction(
      subjectId: subjectId,
      isPresent: false,
      record: record,
    );

    _saveAll();
    notifyListeners();
  }

  // ── Undo ──

  void undo() {
    if (_lastAction == null) return;

    final action = _lastAction!;
    final subject = _subjects.firstWhere((s) => s.id == action.subjectId);

    if (action.isPresent) {
      subject.undoPresent();
    } else {
      subject.undoAbsent();
    }

    _records.remove(action.record);
    _lastAction = null;

    _saveAll();
    notifyListeners();
  }

  // ── Target ──

  void updateTarget(double newTarget) {
    _targetPercentage = newTarget.clamp(1, 100);
    _storage.saveTarget(_targetPercentage);
    notifyListeners();
  }

  // ── Subject Management ──

  void addSubject(String name) {
    final id = 'subj_${DateTime.now().millisecondsSinceEpoch}';
    _subjects.add(Subject(id: id, name: name));
    _saveSubjects();
    notifyListeners();
  }

  void removeSubject(String subjectId) {
    _subjects.removeWhere((s) => s.id == subjectId);
    _records.removeWhere((r) => r.subjectId == subjectId);
    _dutyLeaveRecords.removeWhere((r) => r.subjectId == subjectId);
    _saveAll();
    notifyListeners();
  }

  void renameSubject(String subjectId, String newName) {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.name = newName;
    _saveSubjects();
    notifyListeners();
  }

  void setAttendance(String subjectId, int attended, int total) {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.attended = attended;
    subject.total = total;
    _saveSubjects();
    notifyListeners();
  }

  // ── Duty Leave ──

  void addDutyLeave(String subjectId, String reason) {
    final subject = _subjects.firstWhere((s) => s.id == subjectId);
    subject.addDutyLeave();

    final record = DutyLeaveRecord(
      id: 'dl_${DateTime.now().millisecondsSinceEpoch}',
      subjectId: subjectId,
      subjectName: subject.name,
      date: DateTime.now(),
      reason: reason,
    );
    _dutyLeaveRecords.add(record);

    _saveAll();
    notifyListeners();
  }

  // ── Reset ──

  Future<void> resetAll() async {
    await _storage.clearAll();
    _subjects = [];
    _records = [];
    _dutyLeaveRecords = [];
    _targetPercentage = 75.0;
    _lastAction = null;
    await _storage.saveTarget(_targetPercentage);
    notifyListeners();
  }

  // ── Persistence ──

  Future<void> _saveSubjects() =>
      _storage.saveSubjects(Subject.encodeList(_subjects));

  Future<void> _saveRecords() =>
      _storage.saveRecords(AttendanceRecord.encodeList(_records));

  Future<void> _saveDutyLeaves() =>
      _storage.saveDutyLeaves(DutyLeaveRecord.encodeList(_dutyLeaveRecords));

  Future<void> _saveAll() async {
    await _saveSubjects();
    await _saveRecords();
    await _saveDutyLeaves();
  }
}

class _UndoAction {
  final String subjectId;
  final bool isPresent;
  final AttendanceRecord record;

  _UndoAction({
    required this.subjectId,
    required this.isPresent,
    required this.record,
  });
}
