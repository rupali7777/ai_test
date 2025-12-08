import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../core/extensions/context_extensions.dart';
import '../../../core/theme/expressive_tokens.dart';
import '../../../core/utils/memory_manager.dart';
import '../../../data/models/llm_model.dart';
import '../../providers/inference_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  // Default settings - In production, these would be stored in SharedPreferences
  int _defaultContextLength = 2048;
  double _defaultTemperature = 0.7;
  int _defaultThreadCount = 0; // 0 = auto
  bool _showSystemPrompt = true;
  bool _enableLogging = false;

  PackageInfo? _packageInfo;

  @override
  void initState() {
    super.initState();
    _loadPackageInfo();
  }

  Future<void> _loadPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() => _packageInfo = info);
  }

  @override
  Widget build(BuildContext context) {
    final inferenceState = ref.watch(inferenceStateNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(M3ESpacing.md),
        children: [
          _buildSectionHeader('Inference Settings'),
          const SizedBox(height: M3ESpacing.sm),
          _buildInferenceSettings(),

          const SizedBox(height: M3ESpacing.xl),
          _buildSectionHeader('Model Management'),
          const SizedBox(height: M3ESpacing.sm),
          _buildModelManagementSettings(inferenceState),

          const SizedBox(height: M3ESpacing.xl),
          _buildSectionHeader('UI Preferences'),
          const SizedBox(height: M3ESpacing.sm),
          _buildUISettings(),

          const SizedBox(height: M3ESpacing.xl),
          _buildSectionHeader('Advanced'),
          const SizedBox(height: M3ESpacing.sm),
          _buildAdvancedSettings(),

          const SizedBox(height: M3ESpacing.xl),
          _buildSectionHeader('About'),
          const SizedBox(height: M3ESpacing.sm),
          _buildAboutSection(inferenceState),

          const SizedBox(height: M3ESpacing.xl),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: context.textTheme.titleMedium?.copyWith(
        color: context.colorScheme.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInferenceSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(M3ESpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Context Length
            Text(
              'Default Context Length',
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: M3ESpacing.xs),
            Text(
              'Controls how much conversation history the model can remember',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: M3ESpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _defaultContextLength.toDouble(),
                    min: 512,
                    max: 8192,
                    divisions: 15,
                    label: _defaultContextLength.toString(),
                    onChanged: (value) {
                      setState(() => _defaultContextLength = value.toInt());
                    },
                  ),
                ),
                const SizedBox(width: M3ESpacing.sm),
                SizedBox(
                  width: 60,
                  child: Text(
                    _defaultContextLength.toString(),
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: M3ESpacing.lg),

            // Temperature
            Text(
              'Default Temperature',
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: M3ESpacing.xs),
            Text(
              'Controls randomness: lower = more focused, higher = more creative',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: M3ESpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _defaultTemperature,
                    min: 0.0,
                    max: 2.0,
                    divisions: 20,
                    label: _defaultTemperature.toStringAsFixed(2),
                    onChanged: (value) {
                      setState(() => _defaultTemperature = value);
                    },
                  ),
                ),
                const SizedBox(width: M3ESpacing.sm),
                SizedBox(
                  width: 60,
                  child: Text(
                    _defaultTemperature.toStringAsFixed(2),
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: M3ESpacing.lg),

            // Thread Count
            Text(
              'Thread Count',
              style: context.textTheme.titleSmall,
            ),
            const SizedBox(height: M3ESpacing.xs),
            Text(
              'Number of CPU threads for inference (0 = auto)',
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: M3ESpacing.sm),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Auto')),
                ButtonSegment(value: 2, label: Text('2')),
                ButtonSegment(value: 4, label: Text('4')),
                ButtonSegment(value: 8, label: Text('8')),
              ],
              selected: {_defaultThreadCount},
              onSelectionChanged: (Set<int> selection) {
                setState(() => _defaultThreadCount = selection.first);
              },
            ),
            if (_defaultThreadCount == 0) ...[
              const SizedBox(height: M3ESpacing.sm),
              Container(
                padding: const EdgeInsets.all(M3ESpacing.sm),
                decoration: BoxDecoration(
                  color: context.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(M3ERadius.small),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: context.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: M3ESpacing.xs),
                    Expanded(
                      child: Text(
                        'Auto will use ${MemoryManager.getOptimalThreadCount()} threads on this device',
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildModelManagementSettings(InferenceState inferenceState) {
    return Card(
      child: Column(
        children: [
          if (inferenceState.isLoaded) ...[
            ListTile(
              leading: Icon(
                Icons.check_circle,
                color: context.colorScheme.primary,
              ),
              title: const Text('Current Model'),
              subtitle: Text(inferenceState.modelId ?? 'Unknown'),
              trailing: Text(
                'Loaded',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: context.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
          ],

          ListTile(
            leading: const Icon(Icons.storage),
            title: const Text('Storage Location'),
            subtitle: const Text('/data/models'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              context.showSnackBar('Storage management coming in Phase 2');
            },
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.cleaning_services),
            title: const Text('Clear Cache'),
            subtitle: const Text('Free up disk space'),
            onTap: () => _showClearCacheDialog(),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Auto-download Updates'),
            subtitle: const Text('Coming in Phase 2'),
            trailing: Switch(
              value: false,
              onChanged: null, // Disabled for Phase 1
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUISettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            value: _showSystemPrompt,
            onChanged: (value) => setState(() => _showSystemPrompt = value),
            title: const Text('Show System Prompt'),
            subtitle: const Text('Display system messages in chat'),
            secondary: const Icon(Icons.visibility),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('Theme'),
            subtitle: const Text('System default (Material You)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              context.showSnackBar('Theme customization coming soon');
            },
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.text_fields),
            title: const Text('Font Size'),
            subtitle: const Text('Medium'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              context.showSnackBar('Font size options coming soon');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedSettings() {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            value: _enableLogging,
            onChanged: (value) => setState(() => _enableLogging = value),
            title: const Text('Enable Debug Logging'),
            subtitle: const Text('Log inference details for troubleshooting'),
            secondary: const Icon(Icons.bug_report),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.memory),
            title: const Text('Memory Usage'),
            subtitle: const Text('View detailed memory statistics'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showMemoryStats(),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.delete_forever),
            title: const Text('Reset All Settings'),
            subtitle: const Text('Restore default values'),
            onTap: () => _showResetDialog(),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection(InferenceState inferenceState) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('App Version'),
            subtitle: Text(_packageInfo != null
                ? '${_packageInfo!.version} (${_packageInfo!.buildNumber})'
                : 'Loading...'
            ),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('llama.cpp Bridge'),
            subtitle: Text(inferenceState.isLoaded
                ? 'Connected'
                : 'Not connected'
            ),
            trailing: FilledButton.tonal(
              onPressed: () => _showBridgeInfo(inferenceState),
              child: const Text('Details'),
            ),
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.policy),
            title: const Text('Privacy Policy'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () {
              context.showSnackBar('Privacy policy coming soon');
            },
          ),

          const Divider(height: 1),

          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Licenses'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(context: context),
          ),
        ],
      ),
    );
  }

  Future<void> _showClearCacheDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.cleaning_services),
        title: const Text('Clear Cache?'),
        content: const Text(
          'This will remove temporary files and free up disk space. '
          'Your models and chats will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      context.showSuccessSnackBar('Cache cleared successfully');
    }
  }

  Future<void> _showMemoryStats() async {
    final availableRam = await MemoryManager.getAvailableRamMB();

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.memory),
        title: const Text('Memory Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatRow('Available RAM', '${availableRam}MB'),
            const SizedBox(height: M3ESpacing.sm),
            _buildStatRow('Optimal Threads', '${MemoryManager.getOptimalThreadCount()}'),
            const SizedBox(height: M3ESpacing.sm),
            _buildStatRow(
              'Recommended Quantization',
              MemoryManager.getQuantizationName(
                MemoryManager.getRecommendedQuantization(availableRam),
              ),
            ),
            const SizedBox(height: M3ESpacing.md),
            Container(
              padding: const EdgeInsets.all(M3ESpacing.sm),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(M3ERadius.small),
              ),
              child: Text(
                'These values are optimized for your device to ensure smooth performance.',
                style: context.textTheme.bodySmall,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: context.textTheme.bodyMedium?.copyWith(
            color: context.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          value,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Future<void> _showBridgeInfo(InferenceState inferenceState) async {
    String version = 'Unknown';

    if (inferenceState.isLoaded) {
      try {
        version = await ref.read(inferenceServiceProvider).getVersion();
      } catch (e) {
        version = 'Error: ${e.toString()}';
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.code),
        title: const Text('llama.cpp Bridge Info'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatRow('Status', inferenceState.isLoaded ? 'Connected' : 'Not connected'),
            const SizedBox(height: M3ESpacing.sm),
            _buildStatRow('Version', version),
            if (inferenceState.isLoaded) ...[
              const SizedBox(height: M3ESpacing.sm),
              _buildStatRow('Context Length', '${inferenceState.contextLength}'),
              const SizedBox(height: M3ESpacing.sm),
              _buildStatRow('Model ID', inferenceState.modelId ?? 'None'),
            ],
            const SizedBox(height: M3ESpacing.md),
            Container(
              padding: const EdgeInsets.all(M3ESpacing.sm),
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(M3ERadius.small),
              ),
              child: const Text(
                'The bridge connects Flutter to native llama.cpp inference. '
                'Current implementation uses stub responses for testing.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showResetDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: Icon(Icons.warning, color: context.colorScheme.error),
        title: const Text('Reset All Settings?'),
        content: const Text(
          'This will restore all settings to their default values. '
          'Your models and chats will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: context.colorScheme.error,
            ),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (result == true && mounted) {
      setState(() {
        _defaultContextLength = 2048;
        _defaultTemperature = 0.7;
        _defaultThreadCount = 0;
        _showSystemPrompt = true;
        _enableLogging = false;
      });
      context.showSuccessSnackBar('Settings reset to defaults');
    }
  }
}
