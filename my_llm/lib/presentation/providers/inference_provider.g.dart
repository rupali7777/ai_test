// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inference_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$inferenceServiceHash() => r'96e9156397b7abc8aea05a617c0cb3e85c5fffba';

/// Provider for the inference service
///
/// Copied from [inferenceService].
@ProviderFor(inferenceService)
final inferenceServiceProvider = AutoDisposeProvider<InferenceService>.internal(
  inferenceService,
  name: r'inferenceServiceProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$inferenceServiceHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
typedef InferenceServiceRef = AutoDisposeProviderRef<InferenceService>;
String _$inferenceStateNotifierHash() =>
    r'35f934c47a1088aa6e790442c30a9f7ff336bcd0';

/// Provider for inference state management
///
/// Copied from [InferenceStateNotifier].
@ProviderFor(InferenceStateNotifier)
final inferenceStateNotifierProvider =
    AutoDisposeNotifierProvider<
      InferenceStateNotifier,
      InferenceState
    >.internal(
      InferenceStateNotifier.new,
      name: r'inferenceStateNotifierProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$inferenceStateNotifierHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$InferenceStateNotifier = AutoDisposeNotifier<InferenceState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
