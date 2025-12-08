import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'inference_service.dart';

/// Local inference implementation using llama.cpp via MethodChannel
class LocalInferenceService implements InferenceService {
  static const _channel = MethodChannel('com.llmchat.llm_chat/llama');
  static const _eventChannel = EventChannel('com.llmchat.llm_chat/llama_stream');

  bool _isLoaded = false;
  int _contextLength = 0;

  @override
  Future<bool> loadModel(
    String path, {
    int contextLength = 2048,
    int threads = 0,
  }) async {
    try {
      final result = await _channel.invokeMethod<bool>('loadModel', {
        'path': path,
        'contextLength': contextLength,
        'threads': threads,
      });

      _isLoaded = result ?? false;
      _contextLength = contextLength;

      debugPrint('LocalInferenceService: Model loaded = $_isLoaded');
      return _isLoaded;
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Load error - ${e.message}');
      throw InferenceException(
        'Failed to load model: ${e.message}',
        code: e.code,
        details: e.details,
      );
    } catch (e) {
      debugPrint('LocalInferenceService: Unexpected error - $e');
      throw InferenceException('Unexpected error loading model: $e');
    }
  }

  @override
  Future<String> generate(
    String prompt, {
    int maxTokens = 512,
    double temperature = 0.7,
  }) async {
    if (!_isLoaded) {
      throw const InferenceException('No model loaded');
    }

    try {
      final result = await _channel.invokeMethod<String>('generate', {
        'prompt': prompt,
        'maxTokens': maxTokens,
        'temperature': temperature,
      });

      return result ?? '';
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Generate error - ${e.message}');
      throw InferenceException(
        'Failed to generate: ${e.message}',
        code: e.code,
        details: e.details,
      );
    } catch (e) {
      debugPrint('LocalInferenceService: Unexpected error - $e');
      throw InferenceException('Unexpected error during generation: $e');
    }
  }

  @override
  Stream<String> generateStream(
    String prompt, {
    int maxTokens = 512,
    double temperature = 0.7,
  }) async* {
    if (!_isLoaded) {
      throw const InferenceException('No model loaded');
    }

    try {
      // Start generation
      await _channel.invokeMethod('startGeneration', {
        'prompt': prompt,
        'maxTokens': maxTokens,
        'temperature': temperature,
      });

      // Listen to stream
      await for (final token in _eventChannel.receiveBroadcastStream()) {
        if (token is String) {
          yield token;
        } else if (token is Map) {
          // Handle structured data (e.g., completion signal)
          if (token['done'] == true) {
            break;
          }
          if (token['token'] != null) {
            yield token['token'] as String;
          }
        }
      }
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Stream error - ${e.message}');
      throw InferenceException(
        'Failed to stream generation: ${e.message}',
        code: e.code,
        details: e.details,
      );
    } catch (e) {
      debugPrint('LocalInferenceService: Unexpected stream error - $e');
      throw InferenceException('Unexpected error during streaming: $e');
    }
  }

  @override
  Future<void> stopGeneration() async {
    try {
      await _channel.invokeMethod('stopGeneration');
      debugPrint('LocalInferenceService: Generation stopped');
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Stop error - ${e.message}');
      throw InferenceException(
        'Failed to stop generation: ${e.message}',
        code: e.code,
        details: e.details,
      );
    }
  }

  @override
  Future<void> unloadModel() async {
    try {
      await _channel.invokeMethod('freeModel');
      _isLoaded = false;
      _contextLength = 0;
      debugPrint('LocalInferenceService: Model unloaded');
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Unload error - ${e.message}');
      throw InferenceException(
        'Failed to unload model: ${e.message}',
        code: e.code,
        details: e.details,
      );
    }
  }

  @override
  Future<bool> isModelLoaded() async {
    try {
      final result = await _channel.invokeMethod<bool>('isModelLoaded');
      _isLoaded = result ?? false;
      return _isLoaded;
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Check loaded error - ${e.message}');
      return false;
    }
  }

  @override
  Future<int> getContextLength() async {
    try {
      final result = await _channel.invokeMethod<int>('getContextLength');
      _contextLength = result ?? 0;
      return _contextLength;
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Get context length error - ${e.message}');
      return 0;
    }
  }

  @override
  Future<String> getVersion() async {
    try {
      final result = await _channel.invokeMethod<String>('getVersion');
      return result ?? 'Unknown';
    } on PlatformException catch (e) {
      debugPrint('LocalInferenceService: Get version error - ${e.message}');
      return 'Error: ${e.message}';
    }
  }

  /// Get local cached values without calling platform
  bool get isLoadedCached => _isLoaded;
  int get contextLengthCached => _contextLength;
}
