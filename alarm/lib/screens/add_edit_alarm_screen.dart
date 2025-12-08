import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../models/alarm_model.dart';
import '../services/alarm_storage_service.dart';
import '../services/alarm_scheduler_service.dart';
import '../services/voice_service.dart';

class AddEditAlarmScreen extends StatefulWidget {
  final AlarmModel? alarm;

  const AddEditAlarmScreen({super.key, this.alarm});

  @override
  State<AddEditAlarmScreen> createState() => _AddEditAlarmScreenState();
}

class _AddEditAlarmScreenState extends State<AddEditAlarmScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final AlarmStorageService _storageService = AlarmStorageService();
  final AlarmSchedulerService _schedulerService = AlarmSchedulerService();
  final VoiceService _voiceService = VoiceService();

  late TimeOfDay _selectedTime;
  late DateTime _selectedDate;
  late RepeatType _repeatType;
  late List<int> _selectedWeekdays;
  late List<DateTime> _customDates;
  String? _voiceFilePath;
  bool _isRecording = false;
  bool _hasRecording = false;

  @override
  void initState() {
    super.initState();
    if (widget.alarm != null) {
      _nameController.text = widget.alarm!.name;
      _selectedTime = TimeOfDay.fromDateTime(widget.alarm!.time);
      _selectedDate = widget.alarm!.time;
      _repeatType = widget.alarm!.repeatTypeEnum;
      _selectedWeekdays = List.from(widget.alarm!.selectedWeekdays);
      _customDates = widget.alarm!.customDates
          .map((dateStr) => DateTime.parse(dateStr))
          .toList();
      _voiceFilePath = widget.alarm!.voiceFilePath;
      _hasRecording = _voiceFilePath != null;
    } else {
      _nameController.text = 'Alarm';
      _selectedTime = TimeOfDay.now();
      _selectedDate = DateTime.now();
      _repeatType = RepeatType.none;
      _selectedWeekdays = [];
      _customDates = [];
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.alarm == null ? 'Add Alarm' : 'Edit Alarm'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveAlarm,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildNameField(),
            const SizedBox(height: 24),
            _buildTimeSelector(),
            const SizedBox(height: 24),
            _buildRepeatTypeSelector(),
            const SizedBox(height: 16),
            if (_repeatType == RepeatType.weekly) _buildWeekdaySelector(),
            if (_repeatType == RepeatType.custom) _buildCustomDateSelector(),
            if (_repeatType == RepeatType.none) _buildDateSelector(),
            const SizedBox(height: 24),
            _buildVoiceRecorder(),
          ],
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      decoration: const InputDecoration(
        labelText: 'Alarm Name',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.label),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a name';
        }
        return null;
      },
    );
  }

  Widget _buildTimeSelector() {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.access_time),
        title: const Text('Time'),
        subtitle: Text(_selectedTime.format(context)),
        trailing: const Icon(Icons.chevron_right),
        onTap: _selectTime,
      ),
    );
  }

  Widget _buildDateSelector() {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: const Text('Date'),
        subtitle: Text(DateFormat('EEE, MMM d, y').format(_selectedDate)),
        trailing: const Icon(Icons.chevron_right),
        onTap: _selectDate,
      ),
    );
  }

  Widget _buildRepeatTypeSelector() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Repeat',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildRepeatChip('One time', RepeatType.none),
                _buildRepeatChip('Daily', RepeatType.daily),
                _buildRepeatChip('Weekly', RepeatType.weekly),
                _buildRepeatChip('Custom', RepeatType.custom),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepeatChip(String label, RepeatType type) {
    final isSelected = _repeatType == type;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _repeatType = type;
          });
        }
      },
    );
  }

  Widget _buildWeekdaySelector() {
    final weekdays = [
      {'name': 'Mon', 'value': 1},
      {'name': 'Tue', 'value': 2},
      {'name': 'Wed', 'value': 3},
      {'name': 'Thu', 'value': 4},
      {'name': 'Fri', 'value': 5},
      {'name': 'Sat', 'value': 6},
      {'name': 'Sun', 'value': 7},
    ];

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Days',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: weekdays.map((day) {
                final isSelected = _selectedWeekdays.contains(day['value']);
                return FilterChip(
                  label: Text(day['name'] as String),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedWeekdays.add(day['value'] as int);
                      } else {
                        _selectedWeekdays.remove(day['value']);
                      }
                      _selectedWeekdays.sort();
                    });
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomDateSelector() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Custom Dates',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                TextButton.icon(
                  onPressed: _addCustomDate,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Date'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_customDates.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'No custom dates selected',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ..._customDates.asMap().entries.map((entry) {
                final index = entry.key;
                final date = entry.value;
                return ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(DateFormat('EEE, MMM d, y').format(date)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _customDates.removeAt(index);
                      });
                    },
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceRecorder() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Custom Voice Alarm',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            if (!_hasRecording) ...[
              ElevatedButton.icon(
                onPressed: _isRecording ? _stopRecording : _startRecording,
                icon: Icon(_isRecording ? Icons.stop : Icons.mic),
                label: Text(_isRecording ? 'Stop Recording' : 'Record Voice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording ? Colors.red : null,
                  foregroundColor: _isRecording ? Colors.white : null,
                ),
              ),
              if (_isRecording)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Recording...',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ] else ...[
              Row(
                children: [
                  const Icon(Icons.mic, color: Colors.green),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Custom voice recorded')),
                  IconButton(
                    icon: const Icon(Icons.play_arrow, color: Colors.blue),
                    onPressed: _playVoice,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: _deleteVoice,
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _selectTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );

    if (time != null) {
      setState(() {
        _selectedTime = time;
      });
    }
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null) {
      setState(() {
        _selectedDate = date;
      });
    }
  }

  Future<void> _addCustomDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && !_customDates.contains(date)) {
      setState(() {
        _customDates.add(date);
        _customDates.sort();
      });
    }
  }

  Future<void> _startRecording() async {
    final hasPermission = await _voiceService.requestPermissions();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Microphone permission required'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final alarmId = widget.alarm?.id ?? const Uuid().v4();
    final path = await _voiceService.startRecording(alarmId);

    if (path != null) {
      setState(() {
        _isRecording = true;
        _voiceFilePath = path;
      });
    }
  }

  Future<void> _stopRecording() async {
    final path = await _voiceService.stopRecording();
    if (path != null) {
      setState(() {
        _isRecording = false;
        _hasRecording = true;
        _voiceFilePath = path;
      });
    }
  }

  Future<void> _playVoice() async {
    await _voiceService.playVoice(_voiceFilePath);
  }

  Future<void> _deleteVoice() async {
    await _voiceService.deleteVoice(_voiceFilePath);
    setState(() {
      _voiceFilePath = null;
      _hasRecording = false;
    });
  }

  Future<void> _saveAlarm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_repeatType == RepeatType.weekly && _selectedWeekdays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one day for weekly repeat'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_repeatType == RepeatType.custom && _customDates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one custom date'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final now = DateTime.now();
    final alarmDateTime = DateTime(
      _repeatType == RepeatType.none ? _selectedDate.year : now.year,
      _repeatType == RepeatType.none ? _selectedDate.month : now.month,
      _repeatType == RepeatType.none ? _selectedDate.day : now.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final alarm = AlarmModel(
      id: widget.alarm?.id ?? const Uuid().v4(),
      name: _nameController.text,
      time: alarmDateTime,
      isEnabled: true,
      voiceFilePath: _voiceFilePath,
      repeatType: _repeatType.name,
      selectedWeekdays: _selectedWeekdays,
      customDates: _customDates
          .map((date) =>
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}')
          .toList(),
    );

    try {
      if (widget.alarm == null) {
        await _storageService.addAlarm(alarm);
      } else {
        await _storageService.updateAlarm(alarm);
      }

      await _schedulerService.scheduleAlarm(alarm);

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving alarm: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
