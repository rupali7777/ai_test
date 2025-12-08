import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/model_repository.dart';
import 'database_provider.dart';

part 'repository_providers.g.dart';

/// Provider for ChatRepository
@riverpod
ChatRepository chatRepository(ref) {
  final database = ref.watch(appDatabaseProvider);
  return LocalChatRepository(database);
}

/// Provider for ModelRepository
@riverpod
ModelRepository modelRepository(ref) {
  final database = ref.watch(appDatabaseProvider);
  return LocalModelRepository(database);
}
