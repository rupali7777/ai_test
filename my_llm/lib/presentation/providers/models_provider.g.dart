// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$allModelsHash() => r'a21476c66efff127e01de447efbc8c84943aa7e1';

/// Provider for all models (stream)
///
/// Copied from [allModels].
@ProviderFor(allModels)
final allModelsProvider = AutoDisposeStreamProvider<List<LLMModel>>.internal(
  allModels,
  name: r'allModelsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$allModelsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef AllModelsRef = AutoDisposeStreamProviderRef<List<LLMModel>>;
String _$readyModelsHash() => r'd01439bf4916c9033766ea2d2ad35e8ffaac0fcf';

/// Provider for ready models only
///
/// Copied from [readyModels].
@ProviderFor(readyModels)
final readyModelsProvider = AutoDisposeFutureProvider<List<LLMModel>>.internal(
  readyModels,
  name: r'readyModelsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$readyModelsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef ReadyModelsRef = AutoDisposeFutureProviderRef<List<LLMModel>>;
String _$modelsNotifierHash() => r'2dbd4eeb960975e7a988839163f6657bd2e7e781';

/// Notifier for model operations
///
/// Copied from [ModelsNotifier].
@ProviderFor(ModelsNotifier)
final modelsNotifierProvider =
    AutoDisposeAsyncNotifierProvider<ModelsNotifier, List<LLMModel>>.internal(
      ModelsNotifier.new,
      name: r'modelsNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$modelsNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$ModelsNotifier = AutoDisposeAsyncNotifier<List<LLMModel>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
