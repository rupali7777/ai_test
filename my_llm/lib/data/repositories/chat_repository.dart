import 'package:drift/drift.dart';
import '../datasources/local/app_database.dart';
import '../models/chat.dart' as models;
import '../models/message.dart' as models;

/// Abstract repository for chat operations
/// DRY principle: Interface remains same whether data comes from local or remote
abstract class ChatRepository {
  Future<List<models.Chat>> getAllChats();
  Future<models.Chat?> getChatById(String id);
  Future<void> createChat(models.Chat chat);
  Future<void> updateChat(models.Chat chat);
  Future<void> deleteChat(String id);
  Stream<List<models.Chat>> watchAllChats();

  // Message operations
  Future<List<models.Message>> getMessagesForChat(String chatId, {int limit = 50, int offset = 0});
  Future<void> addMessage(models.Message message);
  Future<void> updateMessage(models.Message message);
  Stream<List<models.Message>> watchMessagesForChat(String chatId);
}

/// Local implementation using Drift database
class LocalChatRepository implements ChatRepository {
  final AppDatabase _db;

  LocalChatRepository(this._db);

  @override
  Future<List<models.Chat>> getAllChats() async {
    final chats = await _db.getAllChats();
    return _convertToChatModels(chats);
  }

  @override
  Future<models.Chat?> getChatById(String id) async {
    final chat = await _db.getChatById(id);
    if (chat == null) return null;

    final messages = await _db.watchMessagesForChat(id).first;
    return _convertToChatModel(chat, messages);
  }

  @override
  Future<void> createChat(models.Chat chat) async {
    await _db.insertChat(ChatsCompanion.insert(
      id: chat.id,
      modelId: chat.modelId,
      title: chat.title,
      createdAt: chat.createdAt,
      updatedAt: chat.updatedAt,
      systemPrompt: Value(chat.systemPrompt),
    ));
  }

  @override
  Future<void> updateChat(models.Chat chat) async {
    await _db.updateChat(ChatsCompanion.insert(
      id: chat.id,
      modelId: chat.modelId,
      title: chat.title,
      createdAt: chat.createdAt,
      updatedAt: chat.updatedAt,
      systemPrompt: Value(chat.systemPrompt),
    ));
  }

  @override
  Future<void> deleteChat(String id) async {
    await _db.deleteChat(id);
  }

  @override
  Stream<List<models.Chat>> watchAllChats() {
    return _db.watchAllChats().asyncMap((chats) async {
      return _convertToChatModels(chats);
    });
  }

  @override
  Future<List<models.Message>> getMessagesForChat(String chatId, {int limit = 50, int offset = 0}) async {
    final messages = await _db.getMessagesForChat(chatId, limit: limit, offset: offset);
    return _convertToMessageModels(messages);
  }

  @override
  Future<void> addMessage(models.Message message) async {
    await _db.insertMessage(MessagesCompanion.insert(
      id: message.id,
      chatId: message.chatId,
      role: _convertRole(message.role),
      content: message.content,
      timestamp: message.timestamp,
      isStreaming: Value(message.isStreaming),
      tokenCount: Value(message.tokenCount),
      generationTimeMs: Value(message.generationTimeMs),
    ));
  }

  @override
  Future<void> updateMessage(models.Message message) async {
    await _db.updateMessage(MessagesCompanion.insert(
      id: message.id,
      chatId: message.chatId,
      role: _convertRole(message.role),
      content: message.content,
      timestamp: message.timestamp,
      isStreaming: Value(message.isStreaming),
      tokenCount: Value(message.tokenCount),
      generationTimeMs: Value(message.generationTimeMs),
    ));
  }

  @override
  Stream<List<models.Message>> watchMessagesForChat(String chatId) {
    return _db.watchMessagesForChat(chatId).map((messages) {
      return _convertToMessageModels(messages);
    });
  }

  // Conversion helpers
  List<models.Chat> _convertToChatModels(List<Chat> dbChats) {
    return dbChats.map((chat) {
      return models.Chat(
        id: chat.id,
        modelId: chat.modelId,
        title: chat.title,
        createdAt: chat.createdAt,
        updatedAt: chat.updatedAt,
        messages: [], // Messages loaded separately
        systemPrompt: chat.systemPrompt,
      );
    }).toList();
  }

  models.Chat _convertToChatModel(Chat chat, List<Message> messages) {
    return models.Chat(
      id: chat.id,
      modelId: chat.modelId,
      title: chat.title,
      createdAt: chat.createdAt,
      updatedAt: chat.updatedAt,
      messages: _convertToMessageModels(messages),
      systemPrompt: chat.systemPrompt,
    );
  }

  List<models.Message> _convertToMessageModels(List<Message> dbMessages) {
    return dbMessages.map((msg) {
      return models.Message(
        id: msg.id,
        chatId: msg.chatId,
        role: _convertToModelRole(msg.role),
        content: msg.content,
        timestamp: msg.timestamp,
        isStreaming: msg.isStreaming,
        tokenCount: msg.tokenCount,
        generationTimeMs: msg.generationTimeMs,
      );
    }).toList();
  }

  MessageRole _convertRole(models.MessageRole role) {
    return switch (role) {
      models.MessageRole.user => MessageRole.user,
      models.MessageRole.assistant => MessageRole.assistant,
      models.MessageRole.system => MessageRole.system,
    };
  }

  models.MessageRole _convertToModelRole(MessageRole dbRole) {
    return switch (dbRole) {
      MessageRole.user => models.MessageRole.user,
      MessageRole.assistant => models.MessageRole.assistant,
      MessageRole.system => models.MessageRole.system,
    };
  }
}
