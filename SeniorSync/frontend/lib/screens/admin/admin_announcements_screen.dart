import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';

class AdminAnnouncementsScreen extends StatefulWidget {
  const AdminAnnouncementsScreen({super.key});

  @override
  State<AdminAnnouncementsScreen> createState() =>
      _AdminAnnouncementsScreenState();
}

class _AdminAnnouncementsScreenState extends State<AdminAnnouncementsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _priorityFilter = 'all';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAnnouncementSheet({AnnouncementItem? existing}) async {
    final isEdit = existing != null;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final msgCtrl = TextEditingController(text: existing?.message ?? '');
    final catCtrl = TextEditingController(text: existing?.category ?? 'Health');
    String priority = existing?.priority ?? 'info';
    bool pinned = existing?.pinned ?? false;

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
                Text(isEdit ? 'Edit Announcement' : 'Publish Announcement',
                    style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Message'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: catCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: priority,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'Priority'),
                        items: const [
                          DropdownMenuItem(value: 'info', child: Text('Info')),
                          DropdownMenuItem(
                              value: 'important', child: Text('Important')),
                        ],
                        onChanged: (v) {
                          if (v != null) setSheetState(() => priority = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Pin to top of user dashboard'),
                  value: pinned,
                  onChanged: (v) => setSheetState(() => pinned = v),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.violet,
                  ),
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty ||
                        msgCtrl.text.trim().isEmpty) {
                      return;
                    }
                    final err = await context
                        .read<AdminDataProvider>()
                        .saveAnnouncement(
                          id: existing?.id,
                          title: titleCtrl.text.trim(),
                          message: msgCtrl.text.trim(),
                          category: catCtrl.text.trim().isEmpty
                              ? 'General'
                              : catCtrl.text.trim(),
                          priority: priority,
                          pinned: pinned,
                        );
                    if (!ctx.mounted) return;
                    Navigator.of(ctx).pop();
                    if (err != null && mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            backgroundColor: AppColors.sosDark,
                            content: Text(err)),
                      );
                    }
                  },
                  icon: Icon(
                      isEdit ? Icons.save_rounded : Icons.campaign_rounded),
                  label: Text(
                      isEdit ? 'Save Announcement' : 'Publish Announcement'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    msgCtrl.dispose();
    catCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final filtered = adminData.announcements.where((a) {
      if (_priorityFilter != 'all' && a.priority != _priorityFilter) {
        return false;
      }
      if (_query.isEmpty) return true;
      return a.title.toLowerCase().contains(_query) ||
          a.message.toLowerCase().contains(_query) ||
          a.category.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-ann',
        backgroundColor: AppColors.violet,
        foregroundColor: Colors.white,
        onPressed: () => _showAnnouncementSheet(),
        icon: const Icon(Icons.campaign_rounded),
        label: const Text('New Post'),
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
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: const InputDecoration(
                labelText: 'Search announcements',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _priorityFilter == 'all',
                  onSelected: (_) => setState(() => _priorityFilter = 'all'),
                ),
                ChoiceChip(
                  label: const Text('Important'),
                  selected: _priorityFilter == 'important',
                  onSelected: (_) =>
                      setState(() => _priorityFilter = 'important'),
                ),
                ChoiceChip(
                  label: const Text('Info'),
                  selected: _priorityFilter == 'info',
                  onSelected: (_) => setState(() => _priorityFilter = 'info'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              EmptyStateCard(
                icon: Icons.campaign_outlined,
                title: 'No announcements found',
                subtitle: 'Publish important updates for all SeniorSync users.',
                actionLabel: 'Publish Announcement',
                onAction: () => _showAnnouncementSheet(),
              )
            else
              ...filtered.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (a.pinned) ...[
                                const Icon(Icons.push_pin_rounded,
                                    color: AppColors.amber, size: 20),
                                const SizedBox(width: 6),
                              ],
                              Expanded(
                                child: Text(a.title,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (val) {
                                  if (val == 'edit') {
                                    _showAnnouncementSheet(existing: a);
                                  } else if (val == 'delete') {
                                    adminData.deleteAnnouncement(a.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                      value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete',
                                        style: TextStyle(color: AppColors.sos)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(a.message,
                              style: Theme.of(context).textTheme.bodyLarge),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              StatusBadge(
                                label: a.priority.toUpperCase(),
                                color: a.priority == 'important'
                                    ? AppColors.amber
                                    : AppColors.primaryDark,
                                backgroundColor: a.priority == 'important'
                                    ? AppColors.amberLight
                                    : AppColors.primaryLight,
                              ),
                              Text(
                                '${a.category} • ${DateFormat('MMM d, y').format(a.createdAt)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
