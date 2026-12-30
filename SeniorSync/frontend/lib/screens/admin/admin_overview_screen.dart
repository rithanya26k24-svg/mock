import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';
import '../notifications_screen.dart';
import 'admin_announcements_screen.dart';
import 'admin_attendance_screen.dart';
import 'admin_venues_screen.dart';

class AdminOverviewScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const AdminOverviewScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final stats = adminData.stats;
    final recentRegs = adminData.recentRegistrations;
    final upcomingEvents = adminData.upcomingEvents;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Admin Console'),
            Text(
              'Signed in as ${auth.user?.name ?? 'Administrator'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                tooltip: 'Notifications',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(isAdmin: true),
                  ),
                ),
                icon: const Icon(Icons.notifications_outlined, size: 28),
              ),
              if (adminData.unreadNotificationsCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: IgnorePointer(
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                      decoration: const BoxDecoration(
                        color: AppColors.sos,
                        shape: BoxShape.circle,
                      ),
                      constraints:
                          const BoxConstraints(minWidth: 18, minHeight: 18),
                      child: Center(
                        child: Text(
                          '${adminData.unreadNotificationsCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: StatusBadge(
              label: stats.databaseStatus == 'connected'
                  ? 'MongoDB'
                  : adminData.demoMode
                      ? 'Demo'
                      : 'Offline',
              color: stats.databaseStatus == 'connected'
                  ? AppColors.sage
                  : AppColors.violet,
              backgroundColor: stats.databaseStatus == 'connected'
                  ? AppColors.sageLight
                  : AppColors.violetLight,
              icon: Icons.storage_rounded,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => adminData.syncAll(isDemoMode: auth.isDemoMode),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            8,
            ResponsiveBreakpoints.horizontalPadding(context),
            32,
          ),
          children: [
            if (adminData.error != null) ...[
              Card(
                color: AppColors.sosLight,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    adminData.error!,
                    style: const TextStyle(
                      color: AppColors.sosDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Statistics Grid: Total Members, Total Events, Attendance Rate, Active Alerts
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  _AdminStatCard(
                    icon: Icons.group_rounded,
                    color: AppColors.primary,
                    bgColor: AppColors.primaryLight,
                    label: 'Total Members',
                    value: '${stats.totalMembers}',
                    subtitle: '${stats.adminUsers} admin',
                    onTap: () => onNavigateTab(2),
                  ),
                  _AdminStatCard(
                    icon: Icons.event_rounded,
                    color: AppColors.violet,
                    bgColor: AppColors.violetLight,
                    label: 'Total Events',
                    value: '${stats.totalEvents}',
                    subtitle: '${stats.upcomingEventsCount} upcoming',
                    onTap: () => onNavigateTab(1),
                  ),
                  _AdminStatCard(
                    icon: Icons.fact_check_rounded,
                    color: AppColors.sage,
                    bgColor: AppColors.sageLight,
                    label: 'Attendance',
                    value: '${stats.attendanceRate}%',
                    subtitle:
                        '${stats.attendancePresent}/${stats.attendanceTotal} present',
                    onTap: () => onNavigateTab(1),
                  ),
                  _AdminStatCard(
                    icon: Icons.warning_amber_rounded,
                    color:
                        stats.activeAlerts > 0 ? AppColors.sos : AppColors.blue,
                    bgColor: stats.activeAlerts > 0
                        ? AppColors.sosLight
                        : AppColors.blueLight,
                    label: 'Active Alerts',
                    value: '${stats.activeAlerts}',
                    subtitle: '${stats.resolvedAlerts} resolved',
                    onTap: () => onNavigateTab(3),
                  ),
                ];

                final columns = constraints.maxWidth >= 620 ? 4 : 2;
                const spacing = 12.0;
                final cardWidth =
                    (constraints.maxWidth - spacing * (columns - 1)) / columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: cards
                      .map((c) => SizedBox(width: cardWidth, child: c))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 22),

            // Management Shortcuts
            const SectionHeader(title: 'Management Shortcuts'),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.violet,
                    ),
                    onPressed: () => onNavigateTab(1),
                    icon: const Icon(Icons.event_note_rounded),
                    label: const Text('Manage Events'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => onNavigateTab(2),
                    icon: const Icon(Icons.manage_accounts_rounded),
                    label: const Text('Manage Members'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.location_on_outlined,
                      size: 18, color: AppColors.violet),
                  label: const Text('Venues'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminVenuesScreen(),
                    ),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.campaign_outlined,
                      size: 18, color: AppColors.amber),
                  label: const Text('Announcements'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminAnnouncementsScreen(),
                    ),
                  ),
                ),
                ActionChip(
                  avatar: const Icon(Icons.fact_check_outlined,
                      size: 18, color: AppColors.sage),
                  label: const Text('Attendance Reports'),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminAttendanceScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Recent Registrations
            SectionHeader(
              title: 'Recent Registrations',
              actionLabel: 'All members',
              onAction: () => onNavigateTab(2),
            ),
            const SizedBox(height: 8),
            if (recentRegs.isEmpty)
              const EmptyStateCard(
                icon: Icons.person_add_outlined,
                title: 'No recent registrations',
                subtitle: 'Newly registered members will appear here.',
              )
            else
              ...recentRegs.take(4).map(
                    (member) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          leading: CircleAvatar(
                            backgroundColor: member.isAdmin
                                ? AppColors.violetLight
                                : AppColors.primaryLight,
                            child: Icon(
                              member.isAdmin
                                  ? Icons.admin_panel_settings_rounded
                                  : Icons.person_rounded,
                              color: member.isAdmin
                                  ? AppColors.violet
                                  : AppColors.primaryDark,
                            ),
                          ),
                          title: Text(
                            member.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16.5,
                            ),
                          ),
                          subtitle: Text(
                            '${member.email}${member.createdAt != null ? '\nJoined ${DateFormat('MMM d, y').format(member.createdAt!)}' : ''}',
                          ),
                          isThreeLine: member.createdAt != null,
                          trailing: StatusBadge(
                            label: member.isAdmin ? 'ADMIN' : 'MEMBER',
                            color: member.isAdmin
                                ? AppColors.violet
                                : AppColors.primaryDark,
                            backgroundColor: member.isAdmin
                                ? AppColors.violetLight
                                : AppColors.primaryLight,
                          ),
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 20),

            // Upcoming Events
            SectionHeader(
              title: 'Upcoming Events',
              actionLabel: 'Manage',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 8),
            if (upcomingEvents.isEmpty)
              EmptyStateCard(
                icon: Icons.event_available_outlined,
                title: 'No upcoming events',
                subtitle: 'Tap Manage Events to publish a community event.',
                actionLabel: 'Manage Events',
                onAction: () => onNavigateTab(1),
              )
            else
              ...upcomingEvents.take(3).map(
                    (ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => onNavigateTab(1),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.violetLight,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        DateFormat('MMM')
                                            .format(ev.dateTime)
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.violet,
                                        ),
                                      ),
                                      Text(
                                        DateFormat('d').format(ev.dateTime),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.violet,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ev.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${ev.provider} • ${DateFormat('h:mm a').format(ev.dateTime)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                      if (ev.venue.isNotEmpty)
                                        Text(
                                          '${ev.venue} • Cap: ${ev.capacity}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            color: AppColors.textMuted,
                                          ),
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
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String label;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _AdminStatCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
