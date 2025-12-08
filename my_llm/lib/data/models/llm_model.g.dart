// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'llm_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$LLMModelImpl _$$LLMModelImplFromJson(Map<String, dynamic> json) =>
    _$LLMModelImpl(
      id: json['id'] as String,
      name: json['name'] as String,
      fileName: json['fileName'] as String,
      sizeBytes: (json['sizeBytes'] as num).toInt(),
      quantization: $enumDecode(
        _$ModelQuantizationEnumMap,
        json['quantization'],
      ),
      contextLength: (json['contextLength'] as num).toInt(),
      status:
          $enumDecodeNullable(_$ModelStatusEnumMap, json['status']) ??
          ModelStatus.notDownloaded,
      localPath: json['localPath'] as String?,
      downloadedAt: json['downloadedAt'] == null
          ? null
          : DateTime.parse(json['downloadedAt'] as String),
      metadata: json['metadata'] as Map<String, dynamic>? ?? const {},
    );

Map<String, dynamic> _$$LLMModelImplToJson(_$LLMModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'fileName': instance.fileName,
      'sizeBytes': instance.sizeBytes,
      'quantization': _$ModelQuantizationEnumMap[instance.quantization]!,
      'contextLength': instance.contextLength,
      'status': _$ModelStatusEnumMap[instance.status]!,
      'localPath': instance.localPath,
      'downloadedAt': instance.downloadedAt?.toIso8601String(),
      'metadata': instance.metadata,
    };

const _$ModelQuantizationEnumMap = {
  ModelQuantization.q2_k: 'q2_k',
  ModelQuantization.q3_k_m: 'q3_k_m',
  ModelQuantization.q4_0: 'q4_0',
  ModelQuantization.q4_k_m: 'q4_k_m',
  ModelQuantization.q5_k_m: 'q5_k_m',
  ModelQuantization.q6_k: 'q6_k',
  ModelQuantization.q8_0: 'q8_0',
  ModelQuantization.f16: 'f16',
  ModelQuantization.f32: 'f32',
};

const _$ModelStatusEnumMap = {
  ModelStatus.notDownloaded: 'notDownloaded',
  ModelStatus.downloading: 'downloading',
  ModelStatus.ready: 'ready',
  ModelStatus.loading: 'loading',
  ModelStatus.error: 'error',
};
