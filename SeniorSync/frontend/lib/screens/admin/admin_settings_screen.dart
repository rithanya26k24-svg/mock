import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  Future<void> _showServerDialog(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final ctrl = TextEditingController(text: settings.baseUrl);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Backend Server URL'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'API Base URL',
            hintText: 'http://10.0.2.2:3000/api',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final ok = await settings.updateBaseUrl(ctrl.text);
              if (!ctx.mounted) return;
              Navigator.of(ctx).pop();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(ok
                      ? 'Backend connected!'
                      : 'Could not reach backend at that URL.'),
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

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Settings')),
      body: ResponsiveScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          8,
          ResponsiveBreakpoints.horizontalPadding(context),
          36,
        ),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.violetLight,
                    child: Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.violet,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Administrator',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          user?.email ?? '',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 6),
                        StatusBadge(
                          label: auth.isDemoMode
                              ? 'ADMIN (Demo Mode)'
                              : 'AUTHORIZED ADMIN',
                          color: AppColors.violet,
                          backgroundColor: AppColors.violetLight,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Display & Server',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.text_fields_rounded),
                  title: const Text('Larger Text'),
                  subtitle:
                      const Text('Increases font size across the entire app'),
                  value: settings.largeText,
                  onChanged: settings.setLargeText,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.contrast_rounded),
                  title: const Text('High Contrast Borders'),
                  subtitle:
                      const Text('Stronger outlines and deeper text colors'),
                  value: settings.highContrast,
                  onChanged: settings.setHighContrast,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.dns_rounded),
                  title: const Text('Backend Server'),
                  subtitle: Text(
                    settings.baseUrl,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: StatusBadge(
                    label: settings.serverReachable ? 'Online' : 'Offline',
                    color: settings.serverReachable
                        ? AppColors.sage
                        : AppColors.textMuted,
                    backgroundColor: settings.serverReachable
                        ? AppColors.sageLight
                        : AppColors.background,
                  ),
                  onTap: () => _showServerDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.sosDark,
              side: const BorderSide(color: AppColors.sosLight, width: 1.5),
            ),
            onPressed: () {
              context.read<AdminDataProvider>().clear();
              context.read<AuthProvider>().logout();
            },
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
