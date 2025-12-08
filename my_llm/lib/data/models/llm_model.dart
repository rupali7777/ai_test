import 'package:freezed_annotation/freezed_annotation.dart';

part 'llm_model.freezed.dart';
part 'llm_model.g.dart';

@freezed
class LLMModel with _$LLMModel {
  const factory LLMModel({
    required String id,
    required String name,
    required String fileName,
    required int sizeBytes,
    required ModelQuantization quantization,
    required int contextLength,
    @Default(ModelStatus.notDownloaded) ModelStatus status,
    String? localPath,
    DateTime? downloadedAt,
    @Default({}) Map<String, dynamic> metadata,
  }) = _LLMModel;

  factory LLMModel.fromJson(Map<String, dynamic> json) =>
      _$LLMModelFromJson(json);
}

enum ModelQuantization {
  q2_k,
  q3_k_m,
  q4_0,
  q4_k_m,
  q5_k_m,
  q6_k,
  q8_0,
  f16,
  f32,
}

enum ModelStatus {
  notDownloaded,
  downloading,
  ready,
  loading,
  error,
}
