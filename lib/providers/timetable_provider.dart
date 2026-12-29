import 'package:flutter/foundation.dart';
import '../models/subject.dart';
import '../services/storage_service.dart';

/// Manages timetable state and persists to local storage.
class TimetableProvider extends ChangeNotifier {
  final StorageService _storage;

  late Timetable _timetable;

  TimetableProvider(this._storage);

  // ── Getters ──

  Timetable get timetable => _timetable;

  List<TimeSlot> slotsForDay(int dayIndex) =>
      _timetable.days[dayIndex] ?? [];

  // ── Initialization ──

  Future<void> init() async {
    final saved = _storage.loadTimetable();
    if (saved != null) {
      _timetable = Timetable.decode(saved);
    } else {
      // Start with empty timetable — no mock data.
      _timetable = Timetable();
    }
    notifyListeners();
  }

  // ── Actions ──

  void addSlot(int dayIndex, TimeSlot slot) {
    _timetable.days.putIfAbsent(dayIndex, () => []);
    _timetable.days[dayIndex]!.add(slot);
    _save();
    notifyListeners();
  }

  void updateSlot(int dayIndex, int slotIndex, TimeSlot slot) {
    _timetable.days[dayIndex]![slotIndex] = slot;
    _save();
    notifyListeners();
  }

  void removeSlot(int dayIndex, int slotIndex) {
    _timetable.days[dayIndex]!.removeAt(slotIndex);
    _save();
    notifyListeners();
  }

  // ── Reset ──

  Future<void> resetAll() async {
    _timetable = Timetable();
    await _save();
    notifyListeners();
  }

  // ── Persistence ──

  Future<void> _save() => _storage.saveTimetable(_timetable.encode());
}
