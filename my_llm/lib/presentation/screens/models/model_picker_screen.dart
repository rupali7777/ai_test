import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/expressive_tokens.dart';
import '../../../core/utils/memory_manager.dart';
import '../../../data/models/llm_model.dart';
import '../../../data/datasources/local/app_database.dart' as db;
import '../../providers/models_provider.dart';
import '../../providers/inference_provider.dart';
import '../../providers/chat_provider.dart';
import '../../widgets/model_card.dart';
import '../chat/chat_screen.dart';

class ModelPickerScreen extends ConsumerStatefulWidget {
  const ModelPickerScreen({super.key});

  @override
  ConsumerState<ModelPickerScreen> createState() => _ModelPickerScreenState();
}

class _ModelPickerScreenState extends ConsumerState<ModelPickerScreen> {
  bool _showOnlyReady = false;

  @override
  Widget build(BuildContext context) {
    final modelsAsync = ref.watch(modelsNotifierProvider);
    final inferenceState = ref.watch(inferenceStateNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Model'),
        actions: [
          FilterChip(
            label: const Text('Ready Only'),
            selected: _showOnlyReady,
            onSelected: (selected) {
              setState(() => _showOnlyReady = selected);
            },
          ),
          const SizedBox(width: M3ESpacing.sm),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(modelsNotifierProvider.notifier).refresh();
            },
          ),
        ],
      ),
      body: modelsAsync.when(
        data: (models) {
          final filteredModels = _showOnlyReady
              ? models.where((m) => m.status == ModelStatus.ready).toList()
              : models;

          if (filteredModels.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(M3ESpacing.md),
            itemCount: filteredModels.length,
            itemBuilder: (context, index) {
              final model = filteredModels[index];
              final isCurrentModel = inferenceState.isLoaded &&
                  inferenceState.modelId == model.id;

              return Padding(
                padding: const EdgeInsets.only(bottom: M3ESpacing.md),
                child: ModelCard(
                  name: model.name,
                  quantization: _getQuantizationDisplay(model.quantization),
                  size: MemoryManager.formatBytes(model.sizeBytes),
                  contextLength: model.contextLength,
                  status: model.status.name,
                  onTap: model.status == ModelStatus.ready
                      ? () => _selectModel(model)
                      : null,
                  onDownload: model.status == ModelStatus.notDownloaded
                      ? () => _downloadModel(model)
                      : null,
                  onDelete: model.status == ModelStatus.ready &&
                          !isCurrentModel
                      ? () => _confirmDelete(model)
                      : null,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: context.colorScheme.error,
              ),
              const SizedBox(height: M3ESpacing.lg),
              Text(
                'Error loading models',
                style: context.textTheme.headlineSmall,
              ),
              const SizedBox(height: M3ESpacing.sm),
              Text(
                error.toString(),
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: M3ESpacing.lg),
              FilledButton.icon(
                onPressed: () {
                  ref.read(modelsNotifierProvider.notifier).refresh();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddModelDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Model'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(M3ESpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.psychology_outlined,
              size: 64,
              color: context.colorScheme.outline,
            ),
            const SizedBox(height: M3ESpacing.lg),
            Text(
              'No models available',
              style: context.textTheme.headlineSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: M3ESpacing.sm),
            Text(
              'Add a model to get started',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: M3ESpacing.lg),
            FilledButton.icon(
              onPressed: () => _showAddModelDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Model'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectModel(LLMModel model) async {
    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(M3ESpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: M3ESpacing.md),
                Text('Loading model...'),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      // Check if model can be loaded with available memory
      final availableRam = await MemoryManager.getAvailableRamMB();
      final dbQuantization = _convertToDbQuantization(model.quantization);
      final canLoad = await MemoryManager.canLoadModel(
        modelSizeBytes: model.sizeBytes,
        quantization: dbQuantization,
        requestedContextLength: model.contextLength,
      );

      if (!canLoad) {
        if (mounted) {
          Navigator.pop(context); // Close loading dialog
          context.showErrorSnackBar(
            'Not enough memory to load this model. Try a smaller quantization.',
          );
        }
        return;
      }

      // Calculate optimal context length
      final contextLength = MemoryManager.calculateMaxContextLength(
        modelSizeBytes: model.sizeBytes,
        availableRamMB: availableRam,
        quantization: dbQuantization,
      );

      // Load the model
      await ref.read(inferenceStateNotifierProvider.notifier).loadModel(
            modelId: model.id,
            path: model.localPath!,
            contextLength: contextLength,
            threads: MemoryManager.getOptimalThreadCount(),
          );

      if (mounted) {
        Navigator.pop(context); // Close loading dialog

        // Create a new chat and navigate to it
        await ref.read(currentChatNotifierProvider.notifier).createNewChat(
              modelId: model.id,
            );

        context.pushReplacement(const ChatScreen());
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close loading dialog
        context.showErrorSnackBar('Failed to load model: ${e.toString()}');
      }
    }
  }

  void _downloadModel(LLMModel model) {
    context.showSnackBar('Download feature coming in Phase 2');
  }

  void _confirmDelete(LLMModel model) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Model'),
        content: Text('Are you sure you want to delete "${model.name}"? This will free up ${MemoryManager.formatBytes(model.sizeBytes)}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ref.read(modelsNotifierProvider.notifier).deleteModel(model.id);
                if (mounted) {
                  context.showSuccessSnackBar('Model deleted');
                }
              } catch (e) {
                if (mounted) {
                  context.showErrorSnackBar('Failed to delete: ${e.toString()}');
                }
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddModelDialog() {
    final nameController = TextEditingController();
    final pathController = TextEditingController();
    ModelQuantization selectedQuantization = ModelQuantization.q4_k_m;
    int contextLength = 2048;
    int modelSize = 4 * 1024 * 1024 * 1024; // 4GB default

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Model'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Model Name',
                  hintText: 'e.g., Llama 3.2 3B',
                ),
              ),
              const SizedBox(height: M3ESpacing.md),
              TextField(
                controller: pathController,
                decoration: const InputDecoration(
                  labelText: 'Model Path',
                  hintText: '/path/to/model.gguf',
                ),
              ),
              const SizedBox(height: M3ESpacing.md),
              Text(
                'This is a stub dialog. In production, you would select a model file from storage.',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              // Stub implementation
              Navigator.pop(context);
              context.showSnackBar('Add model feature coming soon');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  String _getQuantizationDisplay(ModelQuantization quantization) {
    // Convert from model enum to database enum for MemoryManager
    final dbQuantization = _convertToDbQuantization(quantization);
    return MemoryManager.getQuantizationName(dbQuantization);
  }

  // Conversion helper for enum types
  db.ModelQuantization _convertToDbQuantization(ModelQuantization quantization) {
    return switch (quantization) {
      ModelQuantization.q2_k => db.ModelQuantization.q2_k,
      ModelQuantization.q3_k_m => db.ModelQuantization.q3_k_m,
      ModelQuantization.q4_0 => db.ModelQuantization.q4_0,
      ModelQuantization.q4_k_m => db.ModelQuantization.q4_k_m,
      ModelQuantization.q5_k_m => db.ModelQuantization.q5_k_m,
      ModelQuantization.q6_k => db.ModelQuantization.q6_k,
      ModelQuantization.q8_0 => db.ModelQuantization.q8_0,
      ModelQuantization.f16 => db.ModelQuantization.f16,
      ModelQuantization.f32 => db.ModelQuantization.f32,
    };
  }
}
