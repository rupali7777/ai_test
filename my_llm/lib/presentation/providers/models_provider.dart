import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/models/llm_model.dart';
import 'repository_providers.dart';

part 'models_provider.g.dart';

/// Provider for all models (stream)
@riverpod
Stream<List<LLMModel>> allModels(ref) {
  return ref.watch(modelRepositoryProvider).watchAllModels();
}

/// Provider for ready models only
@riverpod
Future<List<LLMModel>> readyModels(ref) async {
  final repository = ref.watch(modelRepositoryProvider);
  return repository.getReadyModels();
}

/// Notifier for model operations
@riverpod
class ModelsNotifier extends _$ModelsNotifier {
  @override
  FutureOr<List<LLMModel>> build() async {
    final repository = ref.watch(modelRepositoryProvider);
    return repository.getAllModels();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(modelRepositoryProvider);
      return repository.getAllModels();
    });
  }

  Future<void> addModel(LLMModel model) async {
    final repository = ref.read(modelRepositoryProvider);
    await repository.addModel(model);
    ref.invalidateSelf();
  }

  Future<void> updateModel(LLMModel model) async {
    final repository = ref.read(modelRepositoryProvider);
    await repository.updateModel(model);
    ref.invalidateSelf();
  }

  Future<void> deleteModel(String id) async {
    final repository = ref.read(modelRepositoryProvider);
    await repository.deleteModel(id);
    ref.invalidateSelf();
  }

  Future<LLMModel?> getModelById(String id) async {
    final repository = ref.read(modelRepositoryProvider);
    return repository.getModelById(id);
  }
}
