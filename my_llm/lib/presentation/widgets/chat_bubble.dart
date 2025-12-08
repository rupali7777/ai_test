import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/expressive_tokens.dart';

enum ChatBubbleType { user, assistant, system }

class ChatBubble extends StatelessWidget {
  final String content;
  final ChatBubbleType type;
  final bool isStreaming;
  final DateTime? timestamp;

  const ChatBubble({
    required this.content,
    required this.type,
    this.isStreaming = false,
    this.timestamp,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = type == ChatBubbleType.user;
    final isSystem = type == ChatBubbleType.system;

    final backgroundColor = isUser
        ? theme.colorScheme.primaryContainer
        : isSystem
            ? theme.colorScheme.tertiaryContainer
            : theme.colorScheme.surfaceContainerHigh;

    final textColor = isUser
        ? theme.colorScheme.onPrimaryContainer
        : isSystem
            ? theme.colorScheme.onTertiaryContainer
            : theme.colorScheme.onSurface;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(
          horizontal: M3ESpacing.md,
          vertical: M3ESpacing.sm,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: M3ESpacing.md,
          vertical: M3ESpacing.sm,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(M3ERadius.large),
            topRight: const Radius.circular(M3ERadius.large),
            bottomLeft: isUser
                ? const Radius.circular(M3ERadius.large)
                : const Radius.circular(M3ERadius.small),
            bottomRight: isUser
                ? const Radius.circular(M3ERadius.small)
                : const Radius.circular(M3ERadius.large),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSystem)
              Padding(
                padding: const EdgeInsets.only(bottom: M3ESpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: textColor.withOpacity(0.7),
                    ),
                    const SizedBox(width: M3ESpacing.xs),
                    Text(
                      'System',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: textColor.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              content,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: textColor,
              ),
            ),
            if (isStreaming)
              Padding(
                padding: const EdgeInsets.only(top: M3ESpacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          textColor.withOpacity(0.5),
                        ),
                      ),
                    ),
                    const SizedBox(width: M3ESpacing.sm),
                    Text(
                      'Generating...',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: textColor.withOpacity(0.5),
                      ),
                    ),
                  ],
                ),
              ),
            if (timestamp != null && !isStreaming)
              Padding(
                padding: const EdgeInsets.only(top: M3ESpacing.xs),
                child: Text(
                  _formatTimestamp(timestamp!),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: textColor.withOpacity(0.5),
                  ),
                ),
              ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: M3EMotion.medium)
          .slideY(
            begin: 0.2,
            end: 0,
            duration: M3EMotion.medium,
            curve: M3EMotion.expressiveStandard,
          ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else {
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
