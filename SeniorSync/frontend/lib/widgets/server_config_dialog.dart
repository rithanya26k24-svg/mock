import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';

/// Shared Server URL configuration dialog with one-tap presets for
/// physical Android devices (laptop LAN IP), Android Emulator, and localhost.
Future<void> showServerConfigDialog(BuildContext context) async {
  final settings = context.read<SettingsProvider>();
  final ctrl = TextEditingController(text: settings.baseUrl);
  final messenger = ScaffoldMessenger.of(context);

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Backend Server URL'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose a preset or enter your laptop LAN IP (same Wi-Fi network):',
              style: TextStyle(fontSize: 14.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ActionChip(
                  label: const Text('Phone (LAN IP)'),
                  onPressed: () => ctrl.text = ApiConfig.physicalDeviceBaseUrl,
                ),
                ActionChip(
                  label: const Text('Emulator (10.0.2.2)'),
                  onPressed: () => ctrl.text = ApiConfig.emulatorBaseUrl,
                ),
                ActionChip(
                  label: const Text('Localhost'),
                  onPressed: () => ctrl.text = ApiConfig.localhostBaseUrl,
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'API Base URL',
                hintText: ApiConfig.physicalDeviceBaseUrl,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            final result = await settings.updateBaseUrlDetailed(ctrl.text);
            if (!ctx.mounted) return;
            Navigator.of(ctx).pop();
            messenger.showSnackBar(
              SnackBar(
                backgroundColor: result.reachable
                    ? (result.databaseConnected
                        ? AppColors.sage
                        : AppColors.amber)
                    : AppColors.sosDark,
                content: Text(result.message),
                duration: const Duration(seconds: 5),
              ),
            );
          },
          child: const Text('Save & Test'),
        ),
      ],
    ),
  );
  ctrl.dispose();
}
