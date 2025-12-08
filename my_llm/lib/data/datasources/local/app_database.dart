import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'app_database.g.dart';

// Enums for database
enum MessageRole {
  user,
  assistant,
  system,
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

// Tables
class Chats extends Table {
  TextColumn get id => text()();
  TextColumn get modelId => text()();
  TextColumn get title => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get systemPrompt => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class Messages extends Table {
  TextColumn get id => text()();
  TextColumn get chatId => text().references(Chats, #id, onDelete: KeyAction.cascade)();
  TextColumn get role => textEnum<MessageRole>()();
  TextColumn get content => text()();
  DateTimeColumn get timestamp => dateTime()();
  BoolColumn get isStreaming => boolean().withDefault(const Constant(false))();
  IntColumn get tokenCount => integer().nullable()();
  IntColumn get generationTimeMs => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [];
}

class LlmModels extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get fileName => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get quantization => textEnum<ModelQuantization>()();
  IntColumn get contextLength => integer()();
  TextColumn get status => textEnum<ModelStatus>()();
  TextColumn get localPath => text().nullable()();
  DateTimeColumn get downloadedAt => dateTime().nullable()();
  TextColumn get metadata => text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [Chats, Messages, LlmModels])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  // Chat queries
  Future<List<Chat>> getAllChats() => select(chats).get();

  Stream<List<Chat>> watchAllChats() => select(chats)
      .watch();

  Future<Chat?> getChatById(String id) =>
      (select(chats)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertChat(ChatsCompanion chat) => into(chats).insert(chat);

  Future<void> updateChat(ChatsCompanion chat) =>
      (update(chats)..where((t) => t.id.equals(chat.id.value))).write(chat);

  Future<void> deleteChat(String id) =>
      (delete(chats)..where((t) => t.id.equals(id))).go();

  // Message queries with pagination (memory optimized)
  Future<List<Message>> getMessagesForChat(
    String chatId, {
    int limit = 50,
    int offset = 0,
  }) {
    return (select(messages)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([(t) => OrderingTerm.desc(t.timestamp)])
          ..limit(limit, offset: offset))
        .get();
  }

  Stream<List<Message>> watchMessagesForChat(String chatId) {
    return (select(messages)
          ..where((t) => t.chatId.equals(chatId))
          ..orderBy([(t) => OrderingTerm.asc(t.timestamp)]))
        .watch();
  }

  Future<void> insertMessage(MessagesCompanion message) =>
      into(messages).insert(message);

  Future<void> updateMessage(MessagesCompanion message) =>
      (update(messages)..where((t) => t.id.equals(message.id.value)))
          .write(message);

  Future<void> deleteMessage(String id) =>
      (delete(messages)..where((t) => t.id.equals(id))).go();

  // Model queries
  Future<List<LlmModel>> getAllModels() => select(llmModels).get();

  Stream<List<LlmModel>> watchAllModels() => select(llmModels).watch();

  Future<List<LlmModel>> getReadyModels() {
    return (select(llmModels)
          ..where((t) => t.status.equals(ModelStatus.ready.name)))
        .get();
  }

  Future<LlmModel?> getModelById(String id) =>
      (select(llmModels)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertModel(LlmModelsCompanion model) =>
      into(llmModels).insert(model);

  Future<void> updateModel(LlmModelsCompanion model) =>
      (update(llmModels)..where((t) => t.id.equals(model.id.value)))
          .write(model);

  Future<void> deleteModel(String id) =>
      (delete(llmModels)..where((t) => t.id.equals(id))).go();
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'llm_chat.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
