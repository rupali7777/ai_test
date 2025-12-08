import 'dart:convert';
import 'package:drift/drift.dart';
import '../datasources/local/app_database.dart';
import '../models/llm_model.dart' as models;

/// Abstract repository for LLM model operations
abstract class ModelRepository {
  Future<List<models.LLMModel>> getAllModels();
  Future<List<models.LLMModel>> getReadyModels();
  Future<models.LLMModel?> getModelById(String id);
  Future<void> addModel(models.LLMModel model);
  Future<void> updateModel(models.LLMModel model);
  Future<void> deleteModel(String id);
  Stream<List<models.LLMModel>> watchAllModels();
}

/// Local implementation using Drift database
class LocalModelRepository implements ModelRepository {
  final AppDatabase _db;

  LocalModelRepository(this._db);

  @override
  Future<List<models.LLMModel>> getAllModels() async {
    final dbModels = await _db.getAllModels();
    return _convertToModels(dbModels);
  }

  @override
  Future<List<models.LLMModel>> getReadyModels() async {
    final dbModels = await _db.getReadyModels();
    return _convertToModels(dbModels);
  }

  @override
  Future<models.LLMModel?> getModelById(String id) async {
    final dbModel = await _db.getModelById(id);
    if (dbModel == null) return null;
    return _convertToModel(dbModel);
  }

  @override
  Future<void> addModel(models.LLMModel model) async {
    await _db.insertModel(LlmModelsCompanion.insert(
      id: model.id,
      name: model.name,
      fileName: model.fileName,
      sizeBytes: model.sizeBytes,
      quantization: _convertQuantization(model.quantization),
      contextLength: model.contextLength,
      status: _convertStatus(model.status),
      localPath: Value(model.localPath),
      downloadedAt: Value(model.downloadedAt),
      metadata: Value(_encodeMetadata(model.metadata)),
    ));
  }

  @override
  Future<void> updateModel(models.LLMModel model) async {
    await _db.updateModel(LlmModelsCompanion.insert(
      id: model.id,
      name: model.name,
      fileName: model.fileName,
      sizeBytes: model.sizeBytes,
      quantization: _convertQuantization(model.quantization),
      contextLength: model.contextLength,
      status: _convertStatus(model.status),
      localPath: Value(model.localPath),
      downloadedAt: Value(model.downloadedAt),
      metadata: Value(_encodeMetadata(model.metadata)),
    ));
  }

  @override
  Future<void> deleteModel(String id) async {
    await _db.deleteModel(id);
  }

  @override
  Stream<List<models.LLMModel>> watchAllModels() {
    return _db.watchAllModels().map((dbModels) {
      return _convertToModels(dbModels);
    });
  }

  // Conversion helpers
  List<models.LLMModel> _convertToModels(List<LlmModel> dbModels) {
    return dbModels.map(_convertToModel).toList();
  }

  models.LLMModel _convertToModel(LlmModel dbModel) {
    return models.LLMModel(
      id: dbModel.id,
      name: dbModel.name,
      fileName: dbModel.fileName,
      sizeBytes: dbModel.sizeBytes,
      quantization: _convertToModelQuantization(dbModel.quantization),
      contextLength: dbModel.contextLength,
      status: _convertToModelStatus(dbModel.status),
      localPath: dbModel.localPath,
      downloadedAt: dbModel.downloadedAt,
      metadata: _decodeMetadata(dbModel.metadata),
    );
  }

  ModelQuantization _convertQuantization(models.ModelQuantization quantization) {
    return switch (quantization) {
      models.ModelQuantization.q2_k => ModelQuantization.q2_k,
      models.ModelQuantization.q3_k_m => ModelQuantization.q3_k_m,
      models.ModelQuantization.q4_0 => ModelQuantization.q4_0,
      models.ModelQuantization.q4_k_m => ModelQuantization.q4_k_m,
      models.ModelQuantization.q5_k_m => ModelQuantization.q5_k_m,
      models.ModelQuantization.q6_k => ModelQuantization.q6_k,
      models.ModelQuantization.q8_0 => ModelQuantization.q8_0,
      models.ModelQuantization.f16 => ModelQuantization.f16,
      models.ModelQuantization.f32 => ModelQuantization.f32,
    };
  }

  models.ModelQuantization _convertToModelQuantization(ModelQuantization quantization) {
    return switch (quantization) {
      ModelQuantization.q2_k => models.ModelQuantization.q2_k,
      ModelQuantization.q3_k_m => models.ModelQuantization.q3_k_m,
      ModelQuantization.q4_0 => models.ModelQuantization.q4_0,
      ModelQuantization.q4_k_m => models.ModelQuantization.q4_k_m,
      ModelQuantization.q5_k_m => models.ModelQuantization.q5_k_m,
      ModelQuantization.q6_k => models.ModelQuantization.q6_k,
      ModelQuantization.q8_0 => models.ModelQuantization.q8_0,
      ModelQuantization.f16 => models.ModelQuantization.f16,
      ModelQuantization.f32 => models.ModelQuantization.f32,
    };
  }

  ModelStatus _convertStatus(models.ModelStatus status) {
    return switch (status) {
      models.ModelStatus.notDownloaded => ModelStatus.notDownloaded,
      models.ModelStatus.downloading => ModelStatus.downloading,
      models.ModelStatus.ready => ModelStatus.ready,
      models.ModelStatus.loading => ModelStatus.loading,
      models.ModelStatus.error => ModelStatus.error,
    };
  }

  models.ModelStatus _convertToModelStatus(ModelStatus status) {
    return switch (status) {
      ModelStatus.notDownloaded => models.ModelStatus.notDownloaded,
      ModelStatus.downloading => models.ModelStatus.downloading,
      ModelStatus.ready => models.ModelStatus.ready,
      ModelStatus.loading => models.ModelStatus.loading,
      ModelStatus.error => models.ModelStatus.error,
    };
  }

  String _encodeMetadata(Map<String, dynamic> metadata) {
    return json.encode(metadata);
  }

  Map<String, dynamic> _decodeMetadata(String metadata) {
    try {
      return json.decode(metadata) as Map<String, dynamic>;
    } catch (e) {
      return {};
    }
  }
}
