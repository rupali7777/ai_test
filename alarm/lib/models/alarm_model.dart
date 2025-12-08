import 'package:hive/hive.dart';

part 'alarm_model.g.dart';

enum RepeatType {
  none,
  daily,
  weekly,
  custom,
}

@HiveType(typeId: 0)
class AlarmModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime time;

  @HiveField(3)
  bool isEnabled;

  @HiveField(4)
  String? voiceFilePath;

  @HiveField(5)
  String repeatType;

  @HiveField(6)
  List<int> selectedWeekdays;

  @HiveField(7)
  List<String> customDates;

  AlarmModel({
    required this.id,
    required this.name,
    required this.time,
    this.isEnabled = true,
    this.voiceFilePath,
    this.repeatType = 'none',
    this.selectedWeekdays = const [],
    this.customDates = const [],
  });

  RepeatType get repeatTypeEnum {
    switch (repeatType) {
      case 'daily':
        return RepeatType.daily;
      case 'weekly':
        return RepeatType.weekly;
      case 'custom':
        return RepeatType.custom;
      default:
        return RepeatType.none;
    }
  }

  set repeatTypeEnum(RepeatType type) {
    repeatType = type.name;
  }

  bool shouldRingOn(DateTime date) {
    if (!isEnabled) return false;

    final now = DateTime.now();
    final alarmDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    if (alarmDateTime.isBefore(now)) return false;

    switch (repeatTypeEnum) {
      case RepeatType.none:
        return date.year == time.year &&
            date.month == time.month &&
            date.day == time.day;

      case RepeatType.daily:
        return true;

      case RepeatType.weekly:
        return selectedWeekdays.contains(date.weekday);

      case RepeatType.custom:
        final dateString = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        return customDates.contains(dateString);
    }
  }

  DateTime? getNextAlarmTime() {
    if (!isEnabled) return null;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (repeatTypeEnum) {
      case RepeatType.none:
        final alarmDateTime = DateTime(
          time.year,
          time.month,
          time.day,
          time.hour,
          time.minute,
        );
        return alarmDateTime.isAfter(now) ? alarmDateTime : null;

      case RepeatType.daily:
        var nextAlarm = DateTime(
          today.year,
          today.month,
          today.day,
          time.hour,
          time.minute,
        );
        if (nextAlarm.isBefore(now) || nextAlarm.isAtSameMomentAs(now)) {
          nextAlarm = nextAlarm.add(const Duration(days: 1));
        }
        return nextAlarm;

      case RepeatType.weekly:
        if (selectedWeekdays.isEmpty) return null;

        for (int i = 0; i < 7; i++) {
          final checkDate = today.add(Duration(days: i));
          if (selectedWeekdays.contains(checkDate.weekday)) {
            final alarmDateTime = DateTime(
              checkDate.year,
              checkDate.month,
              checkDate.day,
              time.hour,
              time.minute,
            );
            if (alarmDateTime.isAfter(now)) {
              return alarmDateTime;
            }
          }
        }
        return null;

      case RepeatType.custom:
        if (customDates.isEmpty) return null;

        DateTime? nextAlarm;
        for (final dateString in customDates) {
          final parts = dateString.split('-');
          if (parts.length != 3) continue;

          final date = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
            time.hour,
            time.minute,
          );

          if (date.isAfter(now)) {
            if (nextAlarm == null || date.isBefore(nextAlarm)) {
              nextAlarm = date;
            }
          }
        }
        return nextAlarm;
    }
  }

  AlarmModel copyWith({
    String? id,
    String? name,
    DateTime? time,
    bool? isEnabled,
    String? voiceFilePath,
    String? repeatType,
    List<int>? selectedWeekdays,
    List<String>? customDates,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      name: name ?? this.name,
      time: time ?? this.time,
      isEnabled: isEnabled ?? this.isEnabled,
      voiceFilePath: voiceFilePath ?? this.voiceFilePath,
      repeatType: repeatType ?? this.repeatType,
      selectedWeekdays: selectedWeekdays ?? this.selectedWeekdays,
      customDates: customDates ?? this.customDates,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'time': time.toIso8601String(),
      'isEnabled': isEnabled,
      'voiceFilePath': voiceFilePath,
      'repeatType': repeatType,
      'selectedWeekdays': selectedWeekdays,
      'customDates': customDates,
    };
  }

  factory AlarmModel.fromJson(Map<String, dynamic> json) {
    return AlarmModel(
      id: json['id'] as String,
      name: json['name'] as String,
      time: DateTime.parse(json['time'] as String),
      isEnabled: json['isEnabled'] as bool? ?? true,
      voiceFilePath: json['voiceFilePath'] as String?,
      repeatType: json['repeatType'] as String? ?? 'none',
      selectedWeekdays: (json['selectedWeekdays'] as List<dynamic>?)
              ?.map((e) => e as int)
              .toList() ??
          [],
      customDates: (json['customDates'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}
