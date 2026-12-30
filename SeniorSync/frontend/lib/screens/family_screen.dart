import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_data_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';
import 'profile_view_screen.dart';

class FamilyScreen extends StatelessWidget {
  const FamilyScreen({super.key});

  Future<void> _callPhone(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Phone dialer unavailable for $phone')),
      );
    }
  }

  Future<void> _smsPhone(BuildContext context, String phone) async {
    final uri = Uri(scheme: 'sms', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Messaging unavailable for $phone')),
      );
    }
  }

  Future<void> _showAddContactSheet(BuildContext context) async {
    final nameCtrl = TextEditingController();
    final relCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    bool isEmergency = true;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Add Family / Caregiver',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Full Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: relCtrl,
                decoration: const InputDecoration(
                  labelText: 'Relationship',
                  hintText: 'e.g. Daughter, Nurse, Neighbor',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone Number'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Include in SOS Emergency Alerts'),
                value: isEmergency,
                onChanged: (v) => setSheetState(() => isEmergency = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty ||
                      phoneCtrl.text.trim().isEmpty) {
                    return;
                  }
                  await context.read<AppDataProvider>().addContact(
                        name: nameCtrl.text.trim(),
                        relationship: relCtrl.text.trim().isEmpty
                            ? 'Family Member'
                            : relCtrl.text.trim(),
                        phone: phoneCtrl.text.trim(),
                        isEmergency: isEmergency,
                      );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                child: const Text('Save Contact'),
              ),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    relCtrl.dispose();
    phoneCtrl.dispose();
  }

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
    final data = context.watch<AppDataProvider>();
    final settings = context.watch<SettingsProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Family & Settings')),
      body: ResponsiveScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          8,
          ResponsiveBreakpoints.horizontalPadding(context),
          36,
        ),
        children: [
          // Profile Card (tap to view/edit full profile)
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const ProfileViewScreen(),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        (user?.firstName ?? 'S').substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.name ?? 'SeniorSync Member',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            user?.email ?? '',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 6),
                          StatusBadge(
                            label: auth.isDemoMode
                                ? 'User (Demo Mode)'
                                : (user?.isAdmin == true
                                    ? 'Administrator'
                                    : 'User Account'),
                            color: auth.isDemoMode
                                ? AppColors.amber
                                : AppColors.primaryDark,
                            backgroundColor: auth.isDemoMode
                                ? AppColors.amberLight
                                : AppColors.primaryLight,
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textMuted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Family Contacts
          SectionHeader(
            title: 'Care Circle',
            actionLabel: '+ Add',
            onAction: () => _showAddContactSheet(context),
          ),
          const SizedBox(height: 8),
          if (data.contacts.isEmpty)
            EmptyStateCard(
              icon: Icons.people_outline_rounded,
              title: 'No contacts added',
              subtitle:
                  'Add family members or caregivers for quick calls and SOS alerts.',
              actionLabel: 'Add Contact',
              onAction: () => _showAddContactSheet(context),
            )
          else
            ...data.contacts.map(
              (c) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: c.isPrimary
                              ? AppColors.primaryLight
                              : AppColors.background,
                          child: Icon(
                            c.isEmergency
                                ? Icons.shield_rounded
                                : Icons.person_rounded,
                            color: c.isPrimary
                                ? AppColors.primaryDark
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                c.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16.5,
                                ),
                              ),
                              Text(
                                c.relationship,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              Text(
                                c.phone,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          tooltip: 'Call ${c.name}',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => _callPhone(context, c.phone),
                          icon: const Icon(Icons.call_rounded,
                              color: AppColors.primaryDark, size: 24),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Message ${c.name}',
                          style: IconButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () => _smsPhone(context, c.phone),
                          icon: const Icon(Icons.message_rounded,
                              color: AppColors.blue, size: 24),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          if (data.alerts.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Alert History', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            ...data.alerts.take(5).map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        leading: Icon(
                          a.status == 'active'
                              ? Icons.warning_rounded
                              : Icons.check_circle_rounded,
                          color: a.status == 'active'
                              ? AppColors.sos
                              : AppColors.sage,
                        ),
                        title: Text(a.message),
                        subtitle: Text(
                          '${DateFormat('MMM d, h:mm a').format(a.createdAt)} • ${a.status.toUpperCase()}',
                        ),
                        trailing: a.status == 'active'
                            ? TextButton(
                                onPressed: () => data.resolveAlert(a.id),
                                child: const Text('Resolve'),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
          ],

          const SizedBox(height: 18),
          Text('Accessibility & Sync',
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
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Daily Reminders'),
                  subtitle:
                      const Text('Medication and check-in reminder prompts'),
                  value: settings.remindersEnabled,
                  onChanged: settings.setRemindersEnabled,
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
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.sosDark,
              side: const BorderSide(color: AppColors.sosLight, width: 1.5),
            ),
            onPressed: () {
              context.read<AppDataProvider>().clear();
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
