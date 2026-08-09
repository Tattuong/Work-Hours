import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/iap_constants.dart';
import '../models/pay_settings.dart';
import '../core/services/storage_service.dart';

class SettingsProvider extends ChangeNotifier {
  static const _settingsKey = 'wh_pay_settings';
  static const _tagsKey = 'wh_location_tags';
  static const _activeTagKey = 'wh_active_tag';
  static const _remindersKey = 'wh_reminder_settings';

  PaySettings _settings = const PaySettings();
  List<LocationTag> _tags = [];
  String? _activeTagId;
  bool _clockInReminderEnabled = false;
  bool _forgotClockOutReminderEnabled = false;
  int _clockInReminderHour = 7;
  int _clockInReminderMinute = 45;

  PaySettings get settings => _settings;
  List<LocationTag> get tags => List.unmodifiable(_tags);
  String? get activeTagId => _activeTagId;
  bool get clockInReminderEnabled => _clockInReminderEnabled;
  bool get forgotClockOutReminderEnabled => _forgotClockOutReminderEnabled;
  TimeOfDay get clockInReminderTime => TimeOfDay(hour: _clockInReminderHour, minute: _clockInReminderMinute);

  LocationTag? get activeTag {
    if (_activeTagId == null) return null;
    for (final t in _tags) {
      if (t.id == _activeTagId) return t;
    }
    return null;
  }

  Future<void> init() async {
    final data = await StorageService.instance.getData(_settingsKey);
    if (data != null) _settings = PaySettings.fromJson(data);

    final tagList = await StorageService.instance.getDataList(_tagsKey);
    if (tagList != null && tagList.isNotEmpty) {
      _tags = tagList.map(LocationTag.fromJson).toList();
    } else {
      _tags = [
        const LocationTag(id: 'site_a', name: 'Site A', colorIndex: 0),
        const LocationTag(id: 'site_b', name: 'Site B', colorIndex: 1),
        const LocationTag(id: 'warehouse', name: 'Warehouse', colorIndex: 2),
      ];
      await _saveTags();
    }

    _activeTagId = await StorageService.instance.getString(_activeTagKey);
    if (_activeTagId == null && _tags.isNotEmpty) {
      _activeTagId = _tags.first.id;
    }

    final reminderData = await StorageService.instance.getData(_remindersKey);
    if (reminderData != null) {
      _clockInReminderEnabled = reminderData['clockInEnabled'] == true;
      _forgotClockOutReminderEnabled = reminderData['forgotClockOutEnabled'] == true;
      _clockInReminderHour = (reminderData['clockInHour'] as num?)?.toInt() ?? 7;
      _clockInReminderMinute = (reminderData['clockInMinute'] as num?)?.toInt() ?? 45;
    }
    notifyListeners();
  }

  Future<void> updateSettings(PaySettings settings) async {
    _settings = settings;
    await StorageService.instance.saveData(_settingsKey, settings.toJson());
    notifyListeners();
  }

  Future<void> completeOnboarding(PaySettings settings) async {
    await updateSettings(settings.copyWith(onboardingComplete: true));
  }

  Future<void> setActiveTag(String? tagId) async {
    _activeTagId = tagId;
    if (tagId != null) {
      await StorageService.instance.saveString(_activeTagKey, tagId);
    } else {
      await StorageService.instance.remove(_activeTagKey);
    }
    notifyListeners();
  }

  Future<bool> addTag(String name, {required int maxTags}) async {
    if (_tags.length >= maxTags) return false;
    final tag = LocationTag(id: const Uuid().v4(), name: name, colorIndex: _tags.length % 8);
    _tags.add(tag);
    await _saveTags();
    notifyListeners();
    return true;
  }

  Future<void> removeTag(String id) async {
    _tags.removeWhere((t) => t.id == id);
    if (_activeTagId == id) _activeTagId = _tags.isNotEmpty ? _tags.first.id : null;
    await _saveTags();
    notifyListeners();
  }

  Future<void> _saveTags() async {
    await StorageService.instance.saveDataList(_tagsKey, _tags.map((t) => t.toJson()).toList());
  }

  int tagLimit(bool hasPremium) => hasPremium ? IapConstants.premiumTagLimit : IapConstants.freeTagLimit;

  Future<void> setClockInReminderEnabled(bool value) async {
    _clockInReminderEnabled = value;
    await _saveReminders();
    notifyListeners();
  }

  Future<void> setForgotClockOutReminderEnabled(bool value) async {
    _forgotClockOutReminderEnabled = value;
    await _saveReminders();
    notifyListeners();
  }

  Future<void> setClockInReminderTime(TimeOfDay time) async {
    _clockInReminderHour = time.hour;
    _clockInReminderMinute = time.minute;
    await _saveReminders();
    notifyListeners();
  }

  Future<void> _saveReminders() async {
    await StorageService.instance.saveData(_remindersKey, {
      'clockInEnabled': _clockInReminderEnabled,
      'forgotClockOutEnabled': _forgotClockOutReminderEnabled,
      'clockInHour': _clockInReminderHour,
      'clockInMinute': _clockInReminderMinute,
    });
  }
}
