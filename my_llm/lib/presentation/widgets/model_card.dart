import 'package:flutter/material.dart';
import '../../core/theme/expressive_tokens.dart';
import 'expressive_card.dart';

class ModelCard extends StatelessWidget {
  final String name;
  final String quantization;
  final String size;
  final int contextLength;
  final String status;
  final VoidCallback? onTap;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;

  const ModelCard({
    required this.name,
    required this.quantization,
    required this.size,
    required this.contextLength,
    required this.status,
    this.onTap,
    this.onDownload,
    this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ExpressiveCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Model icon
              Container(
                padding: const EdgeInsets.all(M3ESpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(M3ERadius.medium),
                ),
                child: Icon(
                  Icons.psychology,
                  color: theme.colorScheme.onPrimaryContainer,
                  size: 24,
                ),
              ),
              const SizedBox(width: M3ESpacing.md),

              // Model info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: M3ESpacing.xs),
                    Text(
                      '$quantization • $size',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              // Status badge
              _buildStatusBadge(context),
            ],
          ),

          const SizedBox(height: M3ESpacing.md),

          // Context length info
          Row(
            children: [
              Icon(
                Icons.memory,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: M3ESpacing.xs),
              Text(
                '${_formatContextLength(contextLength)} context',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),

          // Action buttons (if applicable)
          if (status == 'notDownloaded' || status == 'ready')
            Padding(
              padding: const EdgeInsets.only(top: M3ESpacing.md),
              child: Row(
                children: [
                  if (status == 'notDownloaded' && onDownload != null)
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onDownload,
                        icon: const Icon(Icons.download),
                        label: const Text('Download'),
                      ),
                    ),
                  if (status == 'ready' && onDelete != null)
                    TextButton.icon(
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Delete'),
                      style: TextButton.styleFrom(
                        foregroundColor: theme.colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    final theme = Theme.of(context);

    Color badgeColor;
    Color textColor;
    IconData icon;
    String label;

    switch (status) {
      case 'ready':
        badgeColor = theme.colorScheme.tertiaryContainer;
        textColor = theme.colorScheme.onTertiaryContainer;
        icon = Icons.check_circle;
        label = 'Ready';
        break;
      case 'downloading':
        badgeColor = theme.colorScheme.secondaryContainer;
        textColor = theme.colorScheme.onSecondaryContainer;
        icon = Icons.download;
        label = 'Downloading';
        break;
      case 'loading':
        badgeColor = theme.colorScheme.secondaryContainer;
        textColor = theme.colorScheme.onSecondaryContainer;
        icon = Icons.hourglass_empty;
        label = 'Loading';
        break;
      case 'error':
        badgeColor = theme.colorScheme.errorContainer;
        textColor = theme.colorScheme.onErrorContainer;
        icon = Icons.error_outline;
        label = 'Error';
        break;
      default:
        badgeColor = theme.colorScheme.surfaceContainerHighest;
        textColor = theme.colorScheme.onSurface;
        icon = Icons.cloud_download;
        label = 'Available';
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: M3ESpacing.sm,
        vertical: M3ESpacing.xs,
      ),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(M3ERadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: M3ESpacing.xs),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatContextLength(int length) {
    if (length >= 1000) {
      return '${(length / 1000).toStringAsFixed(length % 1000 == 0 ? 0 : 1)}K';
    }
    return length.toString();
  }
}
