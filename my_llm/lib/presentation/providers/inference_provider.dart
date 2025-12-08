import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/datasources/inference/inference_service.dart';
import '../../data/datasources/inference/local_inference_service.dart';

part 'inference_provider.g.dart';

/// Provider for the inference service
@riverpod
InferenceService inferenceService(ref) {
  return LocalInferenceService();
}

/// Inference state
class InferenceState {
  final bool isLoaded;
  final String? modelId;
  final int contextLength;
  final bool isGenerating;
  final String? error;

  const InferenceState({
    this.isLoaded = false,
    this.modelId,
    this.contextLength = 0,
    this.isGenerating = false,
    this.error,
  });

  InferenceState copyWith({
    bool? isLoaded,
    String? modelId,
    int? contextLength,
    bool? isGenerating,
    String? error,
  }) {
    return InferenceState(
      isLoaded: isLoaded ?? this.isLoaded,
      modelId: modelId ?? this.modelId,
      contextLength: contextLength ?? this.contextLength,
      isGenerating: isGenerating ?? this.isGenerating,
      error: error ?? this.error,
    );
  }
}

/// Provider for inference state management
@riverpod
class InferenceStateNotifier extends _$InferenceStateNotifier {
  @override
  InferenceState build() {
    return const InferenceState();
  }

  Future<void> loadModel({
    required String modelId,
    required String path,
    required int contextLength,
    int? threads,
  }) async {
    try {
      state = state.copyWith(error: null);

      final service = ref.read(inferenceServiceProvider);
      final success = await service.loadModel(
        path,
        contextLength: contextLength,
        threads: threads ?? 0,
      );

      if (success) {
        state = state.copyWith(
          isLoaded: true,
          modelId: modelId,
          contextLength: contextLength,
        );
      } else {
        state = state.copyWith(
          error: 'Failed to load model',
        );
      }
    } catch (e) {
      state = state.copyWith(
        error: e.toString(),
      );
    }
  }

  Future<String> generate({
    required String prompt,
    int maxTokens = 512,
    double temperature = 0.7,
  }) async {
    if (!state.isLoaded) {
      throw Exception('No model loaded');
    }

    try {
      state = state.copyWith(isGenerating: true, error: null);

      final service = ref.read(inferenceServiceProvider);
      final response = await service.generate(
        prompt,
        maxTokens: maxTokens,
        temperature: temperature,
      );

      state = state.copyWith(isGenerating: false);
      return response;
    } catch (e) {
      state = state.copyWith(
        isGenerating: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Stream<String> generateStream({
    required String prompt,
    int maxTokens = 512,
    double temperature = 0.7,
  }) async* {
    if (!state.isLoaded) {
      throw Exception('No model loaded');
    }

    try {
      state = state.copyWith(isGenerating: true, error: null);

      final service = ref.read(inferenceServiceProvider);
      yield* service.generateStream(
        prompt,
        maxTokens: maxTokens,
        temperature: temperature,
      );

      state = state.copyWith(isGenerating: false);
    } catch (e) {
      state = state.copyWith(
        isGenerating: false,
        error: e.toString(),
      );
      rethrow;
    }
  }

  Future<void> stopGeneration() async {
    try {
      final service = ref.read(inferenceServiceProvider);
      await service.stopGeneration();
      state = state.copyWith(isGenerating: false);
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> unloadModel() async {
    try {
      final service = ref.read(inferenceServiceProvider);
      await service.unloadModel();
      state = const InferenceState();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}
