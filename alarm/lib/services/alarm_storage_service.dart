import 'package:hive_flutter/hive_flutter.dart';
import '../models/alarm_model.dart';

class AlarmStorageService {
  static const String _boxName = 'alarms';
  static const int maxAlarms = 25;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(AlarmModelAdapter());
    await Hive.openBox<AlarmModel>(_boxName);
  }

  Box<AlarmModel> get _box => Hive.box<AlarmModel>(_boxName);

  Future<List<AlarmModel>> getAllAlarms() async {
    return _box.values.toList();
  }

  Future<AlarmModel?> getAlarm(String id) async {
    try {
      return _box.values.firstWhere((alarm) => alarm.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<bool> canAddAlarm() async {
    return _box.length < maxAlarms;
  }

  Future<void> addAlarm(AlarmModel alarm) async {
    if (!await canAddAlarm()) {
      throw Exception('Maximum number of alarms ($maxAlarms) reached');
    }
    await _box.add(alarm);
  }

  Future<void> updateAlarm(AlarmModel alarm) async {
    final index = _box.values.toList().indexWhere((a) => a.id == alarm.id);
    if (index != -1) {
      await _box.putAt(index, alarm);
    } else {
      throw Exception('Alarm not found');
    }
  }

  Future<void> deleteAlarm(String id) async {
    final index = _box.values.toList().indexWhere((a) => a.id == id);
    if (index != -1) {
      await _box.deleteAt(index);
    }
  }

  Future<void> toggleAlarm(String id) async {
    final alarm = await getAlarm(id);
    if (alarm != null) {
      final updated = alarm.copyWith(isEnabled: !alarm.isEnabled);
      await updateAlarm(updated);
    }
  }

  Future<void> clearAllAlarms() async {
    await _box.clear();
  }

  Stream<List<AlarmModel>> watchAlarms() {
    return _box.watch().map((_) => _box.values.toList());
  }

  Future<List<AlarmModel>> getEnabledAlarms() async {
    return _box.values.where((alarm) => alarm.isEnabled).toList();
  }

  Future<int> getAlarmCount() async {
    return _box.length;
  }
}
