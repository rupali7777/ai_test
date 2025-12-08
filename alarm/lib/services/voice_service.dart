import 'dart:io';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class VoiceService {
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  bool _isRecording = false;
  bool _isPlaying = false;

  bool get isRecording => _isRecording;
  bool get isPlaying => _isPlaying;

  Future<bool> requestPermissions() async {
    final micStatus = await Permission.microphone.request();
    final storageStatus = await Permission.storage.request();

    return micStatus.isGranted && (storageStatus.isGranted || storageStatus.isPermanentlyDenied);
  }

  Future<String?> startRecording(String alarmId) async {
    try {
      if (_isRecording) {
        await stopRecording();
      }

      final hasPermission = await requestPermissions();
      if (!hasPermission) {
        throw Exception('Microphone permission not granted');
      }

      final appDir = await getApplicationDocumentsDirectory();
      final voiceDir = Directory('${appDir.path}/voices');
      if (!await voiceDir.exists()) {
        await voiceDir.create(recursive: true);
      }

      final filePath = '${voiceDir.path}/$alarmId.m4a';

      final canRecord = await _recorder.hasPermission();
      if (!canRecord) {
        throw Exception('No recording permission');
      }

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: filePath,
      );

      _isRecording = true;
      return filePath;
    } catch (e) {
      print('Error starting recording: $e');
      _isRecording = false;
      return null;
    }
  }

  Future<String?> stopRecording() async {
    try {
      if (!_isRecording) return null;

      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      print('Error stopping recording: $e');
      _isRecording = false;
      return null;
    }
  }

  Future<void> cancelRecording() async {
    if (_isRecording) {
      await _recorder.stop();
      _isRecording = false;
    }
  }

  Future<bool> playVoice(String? filePath) async {
    try {
      if (filePath == null || filePath.isEmpty) return false;

      final file = File(filePath);
      if (!await file.exists()) {
        print('Voice file not found: $filePath');
        return false;
      }

      await stopPlaying();

      await _player.play(DeviceFileSource(filePath));
      _isPlaying = true;

      _player.onPlayerComplete.listen((_) {
        _isPlaying = false;
      });

      return true;
    } catch (e) {
      print('Error playing voice: $e');
      _isPlaying = false;
      return false;
    }
  }

  Future<void> stopPlaying() async {
    try {
      if (_isPlaying) {
        await _player.stop();
        _isPlaying = false;
      }
    } catch (e) {
      print('Error stopping playback: $e');
    }
  }

  Future<void> pausePlaying() async {
    try {
      if (_isPlaying) {
        await _player.pause();
      }
    } catch (e) {
      print('Error pausing playback: $e');
    }
  }

  Future<void> resumePlaying() async {
    try {
      await _player.resume();
    } catch (e) {
      print('Error resuming playback: $e');
    }
  }

  Future<bool> deleteVoice(String? filePath) async {
    try {
      if (filePath == null || filePath.isEmpty) return false;

      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting voice file: $e');
      return false;
    }
  }

  Future<Duration?> getVoiceDuration(String? filePath) async {
    try {
      if (filePath == null || filePath.isEmpty) return null;

      final file = File(filePath);
      if (!await file.exists()) return null;

      await _player.setSource(DeviceFileSource(filePath));
      return await _player.getDuration();
    } catch (e) {
      print('Error getting voice duration: $e');
      return null;
    }
  }

  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}
