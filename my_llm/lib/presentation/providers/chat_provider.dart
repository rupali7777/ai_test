import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/chat.dart';
import '../../data/models/message.dart';
import 'repository_providers.dart';
import 'inference_provider.dart';

part 'chat_provider.g.dart';

/// Provider for all chats (stream)
@riverpod
Stream<List<Chat>> allChats(ref) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.watchAllChats();
}

/// Provider for messages in a specific chat (stream)
@riverpod
Stream<List<Message>> chatMessages(ref, String chatId) {
  final repository = ref.watch(chatRepositoryProvider);
  return repository.watchMessagesForChat(chatId);
}

/// Current active chat notifier
@riverpod
class CurrentChatNotifier extends _$CurrentChatNotifier {
  @override
  FutureOr<Chat?> build() async {
    return null;
  }

  Future<void> createNewChat({
    required String modelId,
    String? systemPrompt,
  }) async {
    final repository = ref.read(chatRepositoryProvider);

    final chat = Chat(
      id: const Uuid().v4(),
      modelId: modelId,
      title: 'New Chat',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      systemPrompt: systemPrompt,
    );

    await repository.createChat(chat);
    state = AsyncData(chat);
  }

  Future<void> loadChat(String chatId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(chatRepositoryProvider);
      final chat = await repository.getChatById(chatId);
      return chat;
    });
  }

  Future<void> updateChatTitle(String title) async {
    final currentChat = state.value;
    if (currentChat == null) return;

    final repository = ref.read(chatRepositoryProvider);
    final updatedChat = currentChat.copyWith(
      title: title,
      updatedAt: DateTime.now(),
    );

    await repository.updateChat(updatedChat);
    state = AsyncData(updatedChat);
  }

  Future<void> deleteCurrentChat() async {
    final currentChat = state.value;
    if (currentChat == null) return;

    final repository = ref.read(chatRepositoryProvider);
    await repository.deleteChat(currentChat.id);
    state = const AsyncData(null);
  }

  Future<void> sendMessage(String content) async {
    final currentChat = state.value;
    if (currentChat == null) throw Exception('No active chat');

    final repository = ref.read(chatRepositoryProvider);
    final inferenceNotifier = ref.read(inferenceStateNotifierProvider.notifier);

    // Add user message
    final userMessage = Message(
      id: const Uuid().v4(),
      chatId: currentChat.id,
      role: MessageRole.user,
      content: content,
      timestamp: DateTime.now(),
    );

    await repository.addMessage(userMessage);

    // Generate assistant response with streaming
    final startTime = DateTime.now();
    final buffer = StringBuffer();

    // Create streaming assistant message
    final assistantMessageId = const Uuid().v4();
    var assistantMessage = Message(
      id: assistantMessageId,
      chatId: currentChat.id,
      role: MessageRole.assistant,
      content: '',
      timestamp: DateTime.now(),
      isStreaming: true,
    );

    await repository.addMessage(assistantMessage);

    try {
      // Stream the response
      await for (final token in inferenceNotifier.generateStream(
        prompt: _buildPrompt(currentChat, content),
        maxTokens: 512,
      )) {
        buffer.write(token);

        // Update message periodically (every few tokens)
        assistantMessage = assistantMessage.copyWith(
          content: buffer.toString(),
        );
        await repository.updateMessage(assistantMessage);
      }

      // Finalize message
      final generationTime = DateTime.now().difference(startTime).inMilliseconds;
      assistantMessage = assistantMessage.copyWith(
        content: buffer.toString(),
        isStreaming: false,
        generationTimeMs: generationTime,
        tokenCount: buffer.toString().split(' ').length, // Rough estimate
      );

      await repository.updateMessage(assistantMessage);

      // Update chat title if this is the first message
      if (currentChat.title == 'New Chat') {
        final title = _generateTitle(content);
        await updateChatTitle(title);
      }
    } catch (e) {
      // Mark message as failed
      assistantMessage = assistantMessage.copyWith(
        content: buffer.toString().isEmpty ? 'Error: ${e.toString()}' : buffer.toString(),
        isStreaming: false,
      );
      await repository.updateMessage(assistantMessage);
      rethrow;
    }
  }

  Future<void> regenerateLastMessage() async {
    final currentChat = state.value;
    if (currentChat == null) return;

    final repository = ref.read(chatRepositoryProvider);
    final messages = await repository.getMessagesForChat(currentChat.id);

    if (messages.length < 2) return;

    // Find last user message
    final lastUserMessage = messages.reversed.firstWhere(
      (msg) => msg.role == MessageRole.user,
      orElse: () => messages.first,
    );

    // Delete last assistant message
    final lastAssistantMessage = messages.reversed.firstWhere(
      (msg) => msg.role == MessageRole.assistant,
      orElse: () => messages.last,
    );

    await repository.updateMessage(lastAssistantMessage.copyWith(
      content: lastAssistantMessage.content,
    ));

    // Regenerate
    await sendMessage(lastUserMessage.content);
  }

  String _buildPrompt(Chat chat, String userMessage) {
    // Simple prompt building - can be enhanced
    final buffer = StringBuffer();

    if (chat.systemPrompt != null) {
      buffer.writeln('System: ${chat.systemPrompt}');
    }

    buffer.writeln('User: $userMessage');
    buffer.write('Assistant:');

    return buffer.toString();
  }

  String _generateTitle(String firstMessage) {
    // Generate a title from the first message
    final words = firstMessage.split(' ').take(5).join(' ');
    return words.length > 50 ? '${words.substring(0, 50)}...' : words;
  }
}
