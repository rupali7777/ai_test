import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/expressive_tokens.dart';
import '../../providers/chat_provider.dart';
import '../../providers/inference_provider.dart';
import '../../widgets/chat_bubble.dart';

class ChatScreen extends ConsumerStatefulWidget {
  final String? chatId;

  const ChatScreen({
    this.chatId,
    super.key,
  });

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isComposing = false;

  @override
  void initState() {
    super.initState();
    if (widget.chatId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(currentChatNotifierProvider.notifier).loadChat(widget.chatId!);
      });
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: M3EMotion.medium,
          curve: M3EMotion.expressiveStandard,
        );
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isComposing = false);
    _messageController.clear();

    try {
      await ref.read(currentChatNotifierProvider.notifier).sendMessage(text);
      _scrollToBottom();
    } catch (e) {
      if (mounted) {
        context.showErrorSnackBar('Failed to send message: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentChatAsync = ref.watch(currentChatNotifierProvider);
    final inferenceState = ref.watch(inferenceStateNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: currentChatAsync.when(
          data: (chat) => Text(chat?.title ?? 'New Chat'),
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Error'),
        ),
        actions: [
          // Model status indicator
          if (inferenceState.isLoaded)
            Padding(
              padding: const EdgeInsets.only(right: M3ESpacing.sm),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: M3ESpacing.sm,
                    vertical: M3ESpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: context.colorScheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(M3ERadius.full),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: context.colorScheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: M3ESpacing.xs),
                      Text(
                        'Ready',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: context.colorScheme.onTertiaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showChatOptions(context),
          ),
        ],
      ),
      body: currentChatAsync.when(
        data: (chat) {
          if (chat == null) {
            return _buildEmptyState();
          }
          return _buildChatView(chat.id);
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Text('Error: $error'),
        ),
      ),
      bottomNavigationBar: _buildMessageInput(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 64,
            color: context.colorScheme.outline,
          ),
          const SizedBox(height: M3ESpacing.lg),
          Text(
            'No active chat',
            style: context.textTheme.headlineSmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: M3ESpacing.sm),
          Text(
            'Select a model to start chatting',
            style: context.textTheme.bodyMedium?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChatView(String chatId) {
    final messagesStream = ref.watch(chatMessagesProvider(chatId));

    return messagesStream.when(
      data: (messages) {
        if (messages.isEmpty) {
          return _buildWelcomeMessage();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(vertical: M3ESpacing.md),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final message = messages[index];
            return ChatBubble(
              content: message.content,
              type: _convertRole(message.role),
              isStreaming: message.isStreaming,
              timestamp: message.timestamp,
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
    );
  }

  Widget _buildWelcomeMessage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(M3ESpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.waving_hand,
              size: 48,
              color: context.colorScheme.primary,
            ),
            const SizedBox(height: M3ESpacing.lg),
            Text(
              'Hello! How can I help you today?',
              style: context.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: M3ESpacing.md),
            Text(
              'Type a message below to start the conversation',
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    final inferenceState = ref.watch(inferenceStateNotifierProvider);
    final isGenerating = inferenceState.isGenerating;

    return Container(
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: context.colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: M3ESpacing.md,
        right: M3ESpacing.md,
        top: M3ESpacing.md,
        bottom: M3ESpacing.md + context.mediaQuery.padding.bottom,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Message...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(M3ERadius.large),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: M3ESpacing.md,
                  vertical: M3ESpacing.sm,
                ),
              ),
              onChanged: (text) {
                setState(() => _isComposing = text.trim().isNotEmpty);
              },
              onSubmitted: (_) => _isComposing && !isGenerating ? _sendMessage() : null,
              enabled: !isGenerating,
            ),
          ),
          const SizedBox(width: M3ESpacing.sm),
          if (isGenerating)
            IconButton.filled(
              onPressed: () {
                ref.read(inferenceStateNotifierProvider.notifier).stopGeneration();
              },
              icon: const Icon(Icons.stop),
              style: IconButton.styleFrom(
                backgroundColor: context.colorScheme.error,
                foregroundColor: context.colorScheme.onError,
              ),
            )
          else
            IconButton.filled(
              onPressed: _isComposing ? _sendMessage : null,
              icon: const Icon(Icons.send),
            ),
        ],
      ),
    );
  }

  void _showChatOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.refresh),
              title: const Text('Regenerate response'),
              onTap: () {
                Navigator.pop(context);
                ref.read(currentChatNotifierProvider.notifier).regenerateLastMessage();
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Rename chat'),
              onTap: () {
                Navigator.pop(context);
                _showRenameDialog(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete, color: context.colorScheme.error),
              title: Text('Delete chat', style: TextStyle(color: context.colorScheme.error)),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showRenameDialog(BuildContext context) {
    final titleController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename Chat'),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(
            hintText: 'Enter new title',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final title = titleController.text.trim();
              if (title.isNotEmpty) {
                ref.read(currentChatNotifierProvider.notifier).updateChatTitle(title);
                Navigator.pop(context);
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Chat'),
        content: const Text('Are you sure you want to delete this chat? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              ref.read(currentChatNotifierProvider.notifier).deleteCurrentChat();
              Navigator.pop(context);
              Navigator.pop(context); // Go back to chats list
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

  ChatBubbleType _convertRole(role) {
    return switch (role.toString()) {
      'MessageRole.user' => ChatBubbleType.user,
      'MessageRole.assistant' => ChatBubbleType.assistant,
      _ => ChatBubbleType.system,
    };
  }
}
