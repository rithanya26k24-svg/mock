import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/event_card.dart';
import '../../widgets/responsive_layout.dart';

class AdminEventsScreen extends StatelessWidget {
  const AdminEventsScreen({super.key});

  Future<void> _showEventFormSheet(
    BuildContext context, {
    CommunityEvent? existing,
  }) async {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final providerCtrl =
        TextEditingController(text: existing?.provider ?? 'SeniorSync Center');
    final categoryCtrl =
        TextEditingController(text: existing?.specialty ?? 'Community Event');
    final venueCtrl = TextEditingController(text: existing?.venue ?? '');
    final capCtrl =
        TextEditingController(text: (existing?.capacity ?? 50).toString());
    final imageCtrl = TextEditingController(text: existing?.imageUrl ?? '');
    bool published = existing?.published ?? true;
    DateTime pickedDate =
        existing?.dateTime ?? DateTime.now().add(const Duration(days: 2));
    TimeOfDay pickedTime = existing != null
        ? TimeOfDay.fromDateTime(existing.dateTime)
        : const TimeOfDay(hour: 10, minute: 0);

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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEdit ? 'Edit Event' : 'Create New Event',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Event Title',
                    hintText: 'e.g. Health Screening Camp',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Describe the event details for members',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                        ),
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: pickedDate,
                            firstDate: DateTime.now()
                                .subtract(const Duration(days: 30)),
                            lastDate:
                                DateTime.now().add(const Duration(days: 365)),
                          );
                          if (d != null) setSheetState(() => pickedDate = d);
                        },
                        icon: const Icon(Icons.calendar_today_rounded, size: 18),
                        label: Text(DateFormat('MMM d, y').format(pickedDate)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                        ),
                        onPressed: () async {
                          final t = await showTimePicker(
                            context: ctx,
                            initialTime: pickedTime,
                          );
                          if (t != null) setSheetState(() => pickedTime = t);
                        },
                        icon: const Icon(Icons.schedule_rounded, size: 18),
                        label: Text(pickedTime.format(ctx)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: venueCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Venue',
                    hintText: 'e.g. Oakridge Community Hall',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: capCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Capacity',
                          hintText: '50',
                          prefixIcon: Icon(Icons.people_outline_rounded),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: categoryCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: providerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Organizer',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: imageCtrl,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Event Image URL (optional)',
                    hintText: 'https://example.com/event.jpg',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Publish to all registered users'),
                  subtitle: Text(
                    published
                        ? 'Visible immediately on member dashboards'
                        : 'Saved as a draft (admin only)',
                  ),
                  value: published,
                  onChanged: (v) => setSheetState(() => published = v),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.violet,
                  ),
                  onPressed: () async {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final capacity = int.tryParse(capCtrl.text.trim()) ?? 50;
                    final combined = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );

                    final adminProvider = context.read<AdminDataProvider>();
                    final err = isEdit
                        ? await adminProvider.updateEvent(
                            existing.id,
                            title: title,
                            description: descCtrl.text.trim(),
                            provider: providerCtrl.text.trim(),
                            specialty: categoryCtrl.text.trim(),
                            venue: venueCtrl.text.trim(),
                            capacity: capacity < 1 ? 1 : capacity,
                            imageUrl: imageCtrl.text.trim(),
                            published: published,
                            dateTime: combined,
                          )
                        : await adminProvider.createEvent(
                            title: title,
                            description: descCtrl.text.trim(),
                            provider: providerCtrl.text.trim(),
                            specialty: categoryCtrl.text.trim(),
                            venue: venueCtrl.text.trim(),
                            capacity: capacity < 1 ? 1 : capacity,
                            imageUrl: imageCtrl.text.trim(),
                            published: published,
                            dateTime: combined,
                          );

                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    if (err != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.sosDark,
                          content: Text(err),
                        ),
                      );
                    }
                  },
                  icon: Icon(isEdit ? Icons.save_rounded : Icons.publish_rounded),
                  label: Text(isEdit ? 'Save Event Changes' : 'Publish Event'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    descCtrl.dispose();
    providerCtrl.dispose();
    categoryCtrl.dispose();
    venueCtrl.dispose();
    capCtrl.dispose();
    imageCtrl.dispose();
  }

  Future<void> _confirmDelete(BuildContext context, CommunityEvent ev) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Event?'),
        content: Text('Remove "${ev.title}" for all members?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.sos),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AdminDataProvider>().deleteEvent(ev.id);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final upcoming = adminData.events.where((e) => !e.completed).toList();
    final completed = adminData.events.where((e) => e.completed).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Event Management')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-event',
        backgroundColor: AppColors.violet,
        foregroundColor: Colors.white,
        onPressed: () => _showEventFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Event'),
      ),
      body: RefreshIndicator(
        onRefresh: () => adminData.syncAll(isDemoMode: auth.isDemoMode),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            8,
            ResponsiveBreakpoints.horizontalPadding(context),
            96,
          ),
          children: [
            if (adminData.events.isEmpty)
              EmptyStateCard(
                icon: Icons.event_outlined,
                title: 'No events created yet',
                subtitle:
                    'Publish health camps, wellness classes, or community gatherings.',
                actionLabel: 'Create Event',
                onAction: () => _showEventFormSheet(context),
              )
            else ...[
              if (upcoming.isNotEmpty) ...[
                Text('Upcoming (${upcoming.length})',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 10),
                ...upcoming.map(
                  (ev) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CommunityEventCard(
                      event: ev,
                      showPublishBadge: true,
                      onTap: () => _showEventFormSheet(context, existing: ev),
                      trailing: PopupMenuButton<String>(
                        onSelected: (val) {
                          if (val == 'edit') {
                            _showEventFormSheet(context, existing: ev);
                          } else if (val == 'toggle') {
                            context
                                .read<AdminDataProvider>()
                                .toggleEventCompleted(ev.id);
                          } else if (val == 'delete') {
                            _confirmDelete(context, ev);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit Event')),
                          PopupMenuItem(
                              value: 'toggle', child: Text('Mark Completed')),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete Event',
                                style: TextStyle(color: AppColors.sos)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              if (completed.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text('Completed (${completed.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 10),
                ...completed.map(
                  (ev) => Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: CommunityEventCard(
                      event: ev,
                      showPublishBadge: true,
                      trailing: PopupMenuButton<String>(
                        onSelected: (val) {
                          if (val == 'edit') {
                            _showEventFormSheet(context, existing: ev);
                          } else if (val == 'toggle') {
                            context
                                .read<AdminDataProvider>()
                                .toggleEventCompleted(ev.id);
                          } else if (val == 'delete') {
                            _confirmDelete(context, ev);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit Event')),
                          PopupMenuItem(
                              value: 'toggle', child: Text('Mark Upcoming')),
                          PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete Event',
                                style: TextStyle(color: AppColors.sos)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
