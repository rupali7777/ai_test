import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/alarm_model.dart';
import '../services/alarm_storage_service.dart';
import '../services/alarm_scheduler_service.dart';
import 'add_edit_alarm_screen.dart';
import 'package:intl/intl.dart';

class AlarmListScreen extends StatefulWidget {
  const AlarmListScreen({super.key});

  @override
  State<AlarmListScreen> createState() => _AlarmListScreenState();
}

class _AlarmListScreenState extends State<AlarmListScreen> {
  final AlarmStorageService _storageService = AlarmStorageService();
  final AlarmSchedulerService _schedulerService = AlarmSchedulerService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarm Clock'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showInfo,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<AlarmModel>('alarms').listenable(),
        builder: (context, Box<AlarmModel> box, _) {
          final alarms = box.values.toList();

          if (alarms.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.alarm_off,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No alarms yet',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to create an alarm',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: alarms.length,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemBuilder: (context, index) {
              final alarm = alarms[index];
              return _buildAlarmCard(alarm);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _canAddAlarm,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildAlarmCard(AlarmModel alarm) {
    final timeFormat = DateFormat('HH:mm');
    final nextAlarmTime = alarm.getNextAlarmTime();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: InkWell(
        onTap: () => _editAlarm(alarm),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          timeFormat.format(alarm.time),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: alarm.isEnabled ? Colors.black : Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          alarm.name,
                          style: TextStyle(
                            fontSize: 16,
                            color: alarm.isEnabled ? Colors.black87 : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: alarm.isEnabled,
                    onChanged: (value) => _toggleAlarm(alarm),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (alarm.voiceFilePath != null)
                    const Padding(
                      padding: EdgeInsets.only(right: 8),
                      child: Icon(
                        Icons.mic,
                        size: 16,
                        color: Colors.blue,
                      ),
                    ),
                  Expanded(
                    child: Text(
                      _getRepeatText(alarm),
                      style: TextStyle(
                        fontSize: 12,
                        color: alarm.isEnabled ? Colors.grey[600] : Colors.grey,
                      ),
                    ),
                  ),
                  if (nextAlarmTime != null && alarm.isEnabled)
                    Text(
                      _getNextAlarmText(nextAlarmTime),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () => _editAlarm(alarm),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                  TextButton.icon(
                    onPressed: () => _deleteAlarm(alarm),
                    icon: const Icon(Icons.delete, size: 16, color: Colors.red),
                    label: const Text('Delete', style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getRepeatText(AlarmModel alarm) {
    switch (alarm.repeatTypeEnum) {
      case RepeatType.none:
        return 'One time - ${DateFormat('EEE, MMM d, y').format(alarm.time)}';
      case RepeatType.daily:
        return 'Every day';
      case RepeatType.weekly:
        final weekdays = alarm.selectedWeekdays.map((day) {
          return DateFormat.E().format(DateTime(2024, 1, day));
        }).join(', ');
        return 'Every $weekdays';
      case RepeatType.custom:
        return '${alarm.customDates.length} custom dates';
    }
  }

  String _getNextAlarmText(DateTime nextAlarm) {
    final now = DateTime.now();
    final difference = nextAlarm.difference(now);

    if (difference.inMinutes < 60) {
      return 'in ${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return 'in ${difference.inHours}h ${difference.inMinutes % 60}m';
    } else {
      return 'in ${difference.inDays}d';
    }
  }

  Future<void> _canAddAlarm() async {
    final canAdd = await _storageService.canAddAlarm();
    if (!canAdd && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum 25 alarms reached. Please delete some alarms.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (mounted) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AddEditAlarmScreen(),
        ),
      );
    }
  }

  Future<void> _editAlarm(AlarmModel alarm) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditAlarmScreen(alarm: alarm),
      ),
    );
  }

  Future<void> _toggleAlarm(AlarmModel alarm) async {
    final updated = alarm.copyWith(isEnabled: !alarm.isEnabled);
    await _storageService.updateAlarm(updated);

    if (updated.isEnabled) {
      await _schedulerService.scheduleAlarm(updated);
    } else {
      await _schedulerService.cancelAlarm(updated.id);
    }
  }

  Future<void> _deleteAlarm(AlarmModel alarm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Alarm'),
        content: Text('Are you sure you want to delete "${alarm.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _schedulerService.cancelAlarm(alarm.id);
      await _storageService.deleteAlarm(alarm.id);
    }
  }

  void _showInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Alarm Clock Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Maximum alarms: ${AlarmStorageService.maxAlarms}'),
            const SizedBox(height: 8),
            const Text('Features:'),
            const Text('• Voice recording for custom alarm sounds'),
            const Text('• Daily, weekly, and custom date repeats'),
            const Text('• Up to 25 simultaneous alarms'),
            const Text('• Different repeat patterns for each alarm'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
