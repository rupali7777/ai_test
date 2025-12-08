/// Abstract interface for inference services
/// DRY principle: Same interface for local (llama.cpp) and online (API) inference
abstract class InferenceService {
  /// Load a model for inference
  /// Returns true if successful
  Future<bool> loadModel(
    String path, {
    int contextLength = 2048,
    int threads = 0,
  });

  /// Generate text from a prompt (non-streaming)
  Future<String> generate(
    String prompt, {
    int maxTokens = 512,
    double temperature = 0.7,
  });

  /// Generate text from a prompt (streaming)
  Stream<String> generateStream(
    String prompt, {
    int maxTokens = 512,
    double temperature = 0.7,
  });

  /// Stop ongoing generation
  Future<void> stopGeneration();

  /// Unload the current model
  Future<void> unloadModel();

  /// Check if a model is currently loaded
  Future<bool> isModelLoaded();

  /// Get the current context length
  Future<int> getContextLength();

  /// Get the version/info about the inference engine
  Future<String> getVersion();
}

/// Result of an inference operation
class InferenceResult {
  final String text;
  final int? tokenCount;
  final int? generationTimeMs;
  final bool isComplete;

  const InferenceResult({
    required this.text,
    this.tokenCount,
    this.generationTimeMs,
    this.isComplete = true,
  });
}

/// Exception thrown during inference operations
class InferenceException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const InferenceException(
    this.message, {
    this.code,
    this.details,
  });

  @override
  String toString() => 'InferenceException: $message${code != null ? ' (code: $code)' : ''}';
}
