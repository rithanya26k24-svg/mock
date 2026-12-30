import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/admin_data_provider.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';

class NotificationsScreen extends StatefulWidget {
  final bool isAdmin;

  const NotificationsScreen({super.key, this.isAdmin = false});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'all'; // all | unread | read

  IconData _iconForType(String type) {
    switch (type) {
      case 'new_event':
        return Icons.event_available_rounded;
      case 'event_update':
        return Icons.edit_calendar_rounded;
      case 'attendance':
        return Icons.how_to_reg_rounded;
      case 'announcement':
        return Icons.campaign_rounded;
      default:
        return Icons.alarm_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'new_event':
        return AppColors.primary;
      case 'event_update':
        return AppColors.amber;
      case 'attendance':
        return AppColors.violet;
      case 'announcement':
        return AppColors.blue;
      default:
        return AppColors.sage;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<DashboardNotification> allItems;
    final int unreadCount;
    final VoidCallback markAll;
    final ValueChanged<String> markOne;

    if (widget.isAdmin) {
      final adminData = context.watch<AdminDataProvider>();
      allItems = adminData.notifications;
      unreadCount = adminData.unreadNotificationsCount;
      markAll = adminData.markAllNotificationsRead;
      markOne = adminData.markNotificationRead;
    } else {
      final data = context.watch<AppDataProvider>();
      allItems = data.notifications;
      unreadCount = data.unreadNotificationsCount;
      markAll = data.markAllNotificationsRead;
      markOne = data.markNotificationRead;
    }

    final filtered = allItems.where((n) {
      if (_filter == 'unread') return !n.read;
      if (_filter == 'read') return n.read;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: markAll,
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: ResponsiveScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          8,
          ResponsiveBreakpoints.horizontalPadding(context),
          32,
        ),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text('All (${allItems.length})'),
                selected: _filter == 'all',
                onSelected: (_) => setState(() => _filter = 'all'),
              ),
              ChoiceChip(
                label: Text('Unread ($unreadCount)'),
                selected: _filter == 'unread',
                onSelected: (_) => setState(() => _filter = 'unread'),
              ),
              ChoiceChip(
                label: const Text('Read'),
                selected: _filter == 'read',
                onSelected: (_) => setState(() => _filter = 'read'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            const EmptyStateCard(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications here',
              subtitle:
                  'Event reminders, updates, and RSVP alerts will appear here.',
            )
          else
            ...filtered.map((n) {
              final accent = _colorForType(n.type);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  color: n.read ? AppColors.surface : AppColors.primarySurface,
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: CircleAvatar(
                      backgroundColor: n.read
                          ? AppColors.background
                          : accent.withValues(alpha: 0.16),
                      child: Icon(
                        _iconForType(n.type),
                        color: n.read ? AppColors.textMuted : accent,
                      ),
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(
                        fontWeight: n.read ? FontWeight.w600 : FontWeight.w800,
                        fontSize: 16.5,
                      ),
                    ),
                    subtitle: Text(
                      '${n.message}\n${DateFormat('MMM d, y • h:mm a').format(n.createdAt)}',
                    ),
                    isThreeLine: true,
                    trailing: n.read
                        ? const StatusBadge(
                            label: 'Read',
                            color: AppColors.textMuted,
                            backgroundColor: AppColors.background,
                          )
                        : IconButton(
                            tooltip: 'Mark as read',
                            icon: const Icon(
                              Icons.mark_email_read_outlined,
                              color: AppColors.primaryDark,
                            ),
                            onPressed: () => markOne(n.id),
                          ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
