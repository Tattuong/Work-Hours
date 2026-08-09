import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/services/pay_calculator.dart';
import '../core/services/storage_service.dart';
import '../models/shift_entry.dart';

class ShiftProvider extends ChangeNotifier {
  static const _shiftsKey = 'wh_shifts';
  static const _sessionKey = 'wh_active_session';

  List<ShiftEntry> _shifts = [];
  ActiveSession? _activeSession;

  List<ShiftEntry> get shifts => List.unmodifiable(_shifts);
  ActiveSession? get activeSession => _activeSession;
  bool get isClockedIn => _activeSession != null;

  Duration get elapsed {
    final session = _activeSession;
    if (session == null) return Duration.zero;
    var total = DateTime.now().difference(session.start);
    total -= Duration(minutes: session.totalPausedMinutes);
    if (session.isPaused && session.pausedAt != null) {
      total -= DateTime.now().difference(session.pausedAt!);
    }
    return total.isNegative ? Duration.zero : total;
  }

  Future<void> init() async {
    final list = await StorageService.instance.getDataList(_shiftsKey);
    if (list != null) {
      _shifts = list.map(ShiftEntry.fromJson).toList();
    }
    final sessionData = await StorageService.instance.getData(_sessionKey);
    if (sessionData != null) {
      _activeSession = ActiveSession.fromJson(sessionData);
    }
    notifyListeners();
  }

  List<ShiftEntry> shiftsForWeek(DateTime weekDate) => PayCalculator.shiftsForWeek(_shifts, weekDate);

  List<ShiftEntry> shiftsForRange(DateTime start, DateTime end) {
    return _shifts
        .where((s) => !s.date.isBefore(start) && !s.date.isAfter(end))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  ShiftEntry? shiftForDate(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    for (final s in _shifts) {
      final sd = DateTime(s.date.year, s.date.month, s.date.day);
      if (sd == d) return s;
    }
    return null;
  }

  Future<void> clockIn({String? tagId}) async {
    _activeSession = ActiveSession(start: DateTime.now(), tagId: tagId);
    await _saveSession();
    notifyListeners();
  }

  Future<ShiftEntry?> clockOut({int breakMinutes = 0}) async {
    final session = _activeSession;
    if (session == null) return null;

    final now = DateTime.now();
    final shift = ShiftEntry(
      id: const Uuid().v4(),
      date: DateTime(session.start.year, session.start.month, session.start.day),
      start: session.start,
      end: now,
      breakMinutes: breakMinutes,
      tagId: session.tagId,
    );

    _shifts.removeWhere((s) {
      final sd = DateTime(s.date.year, s.date.month, s.date.day);
      final nd = DateTime(shift.date.year, shift.date.month, shift.date.day);
      return sd == nd && !s.isManual;
    });

    _shifts.add(shift);
    _activeSession = null;
    await _saveShifts();
    await StorageService.instance.remove(_sessionKey);
    notifyListeners();
    return shift;
  }

  Future<void> togglePause() async {
    final session = _activeSession;
    if (session == null) return;

    if (session.isPaused) {
      final pausedDuration = session.pausedAt != null ? DateTime.now().difference(session.pausedAt!) : Duration.zero;
      _activeSession = session.copyWith(
        isPaused: false,
        totalPausedMinutes: session.totalPausedMinutes + pausedDuration.inMinutes,
        clearPausedAt: true,
      );
    } else {
      _activeSession = session.copyWith(isPaused: true, pausedAt: DateTime.now());
    }
    await _saveSession();
    notifyListeners();
  }

  Future<void> saveShift(ShiftEntry shift) async {
    _shifts.removeWhere((s) => s.id == shift.id);
    _shifts.add(shift);
    await _saveShifts();
    notifyListeners();
  }

  Future<void> deleteShift(String id) async {
    _shifts.removeWhere((s) => s.id == id);
    await _saveShifts();
    notifyListeners();
  }

  Future<void> _saveShifts() async {
    await StorageService.instance.saveDataList(_shiftsKey, _shifts.map((s) => s.toJson()).toList());
  }

  Future<void> _saveSession() async {
    if (_activeSession != null) {
      await StorageService.instance.saveData(_sessionKey, _activeSession!.toJson());
    }
  }

  String backupJson() {
    return StorageService.encodeList(_shifts.map((s) => s.toJson()).toList());
  }

  Future<void> restoreFromJson(String raw) async {
    final list = StorageService.decodeList(raw);
    _shifts = list.map(ShiftEntry.fromJson).toList();
    await _saveShifts();
    notifyListeners();
  }
}
