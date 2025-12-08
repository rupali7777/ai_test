import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/alarm_model.dart';
import '../services/voice_service.dart';
import '../services/alarm_scheduler_service.dart';

class AlarmRingScreen extends StatefulWidget {
  final AlarmModel alarm;

  const AlarmRingScreen({super.key, required this.alarm});

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen>
    with SingleTickerProviderStateMixin {
  final VoiceService _voiceService = VoiceService();
  final AlarmSchedulerService _schedulerService = AlarmSchedulerService();
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _startAlarmSound();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _voiceService.stopPlaying();
    super.dispose();
  }

  Future<void> _startAlarmSound() async {
    if (widget.alarm.voiceFilePath != null) {
      final played = await _voiceService.playVoice(widget.alarm.voiceFilePath);
      setState(() {
        _isPlaying = played;
      });

      if (played) {
        Future.delayed(const Duration(seconds: 30), () {
          if (mounted && _isPlaying) {
            _voiceService.stopPlaying();
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('HH:mm');

    return Scaffold(
      backgroundColor: Colors.deepPurple[700],
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: _scaleAnimation,
                child: const Icon(
                  Icons.alarm,
                  size: 120,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              Text(
                timeFormat.format(DateTime.now()),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.alarm.name,
                style: const TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              if (widget.alarm.voiceFilePath != null)
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mic, color: Colors.white70, size: 16),
                    SizedBox(width: 4),
                    Text(
                      'Playing custom voice alarm',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              const SizedBox(height: 64),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildActionButton(
                    icon: Icons.snooze,
                    label: 'Snooze\n5 min',
                    color: Colors.orange,
                    onPressed: _snooze,
                  ),
                  _buildActionButton(
                    icon: Icons.alarm_off,
                    label: 'Dismiss',
                    color: Colors.red,
                    onPressed: _dismiss,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(24),
            shape: const CircleBorder(),
            elevation: 8,
          ),
          child: Icon(icon, size: 40),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Future<void> _snooze() async {
    await _voiceService.stopPlaying();

    final nextAlarm = widget.alarm.copyWith(
      time: DateTime.now().add(const Duration(minutes: 5)),
    );
    await _schedulerService.scheduleAlarm(nextAlarm);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _dismiss() async {
    await _voiceService.stopPlaying();

    if (widget.alarm.repeatTypeEnum != RepeatType.none) {
      await _schedulerService.scheduleAlarm(widget.alarm);
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }
}
