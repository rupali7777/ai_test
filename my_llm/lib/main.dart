import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/expressive_tokens.dart';
import 'core/extensions/context_extensions.dart';
import 'presentation/screens/models/model_picker_screen.dart';
import 'presentation/screens/chat/chat_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';
import 'presentation/providers/inference_provider.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        return MaterialApp(
          title: 'LLM Chat',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(dynamicScheme: lightDynamic),
          darkTheme: AppTheme.dark(dynamicScheme: darkDynamic),
          themeMode: ThemeMode.system,
          home: const HomeScreen(),
        );
      },
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inferenceState = ref.watch(inferenceStateNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('LLM Chat'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(M3ESpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              const SizedBox(height: M3ESpacing.lg),
              Icon(
                Icons.chat_bubble_outline,
                size: 64,
                color: context.colorScheme.primary,
              ),
              const SizedBox(height: M3ESpacing.md),
              Text(
                'Welcome to LLM Chat',
                style: context.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: M3ESpacing.sm),
              Text(
                'Local AI inference on your device',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: M3ESpacing.xl),

              // Status Card
              if (inferenceState.isLoaded)
                Card(
                  color: context.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(M3ESpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: context.colorScheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: M3ESpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Model Loaded',
                                style: context.textTheme.titleSmall?.copyWith(
                                  color: context.colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                inferenceState.modelId ?? 'Unknown model',
                                style: context.textTheme.bodySmall?.copyWith(
                                  color: context.colorScheme.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Card(
                  color: context.colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(M3ESpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: M3ESpacing.sm),
                        Expanded(
                          child: Text(
                            'No model loaded. Select a model to start chatting.',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: context.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: M3ESpacing.xl),

              // Action Cards
              Expanded(
                child: ListView(
                  children: [
                    _ActionCard(
                      icon: Icons.psychology,
                      title: 'Select Model',
                      subtitle: 'Choose and load an LLM model',
                      color: context.colorScheme.primaryContainer,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ModelPickerScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: M3ESpacing.md),
                    _ActionCard(
                      icon: Icons.chat,
                      title: 'Start Chatting',
                      subtitle: inferenceState.isLoaded
                          ? 'Continue your conversation'
                          : 'Load a model first',
                      color: context.colorScheme.secondaryContainer,
                      onTap: inferenceState.isLoaded
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ChatScreen(),
                                ),
                              );
                            }
                          : null,
                    ),
                    const SizedBox(height: M3ESpacing.md),
                    _ActionCard(
                      icon: Icons.settings,
                      title: 'Settings',
                      subtitle: 'Configure app preferences',
                      color: context.colorScheme.tertiaryContainer,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Phase 1 Badge
              const SizedBox(height: M3ESpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: M3ESpacing.md,
                  vertical: M3ESpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: context.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(M3ERadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.science,
                      size: 16,
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: M3ESpacing.xs),
                    Text(
                      'Phase 1 MVP • Local Inference',
                      style: context.textTheme.labelSmall?.copyWith(
                        color: context.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: color,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(M3ERadius.large),
        child: Padding(
          padding: const EdgeInsets.all(M3ESpacing.lg),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(M3ESpacing.md),
                decoration: BoxDecoration(
                  color: onTap != null
                      ? Theme.of(context).colorScheme.surface.withOpacity(0.8)
                      : Theme.of(context).colorScheme.surface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(M3ERadius.medium),
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: onTap != null
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                ),
              ),
              const SizedBox(width: M3ESpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: onTap != null
                                ? Theme.of(context).colorScheme.onSurface
                                : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                          ),
                    ),
                    const SizedBox(height: M3ESpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: onTap != null
                                ? Theme.of(context).colorScheme.onSurfaceVariant
                                : Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.3),
                          ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Icons.chevron_right,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
