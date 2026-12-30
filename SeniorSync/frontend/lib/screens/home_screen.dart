import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_card.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/sos_button.dart';
import 'attendance_screen.dart';
import 'profile_view_screen.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  String _greeting(String firstName) {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning, $firstName';
    if (hour < 17) return 'Good afternoon, $firstName';
    return 'Good evening, $firstName';
  }

  Future<void> _submitMood(
      BuildContext context, String mood, String label) async {
    final data = context.read<AppDataProvider>();
    await data.submitCheckin(
      mood,
      note: 'Checked in as "$label" from Today screen.',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            mood == 'need_help' ? AppColors.sosDark : AppColors.sage,
        content: Text(
          mood == 'need_help'
              ? 'We notified your family that you need assistance.'
              : 'Daily check-in shared with your family!',
        ),
      ),
    );
  }

  void _openAttendance(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const AttendanceScreen()),
    );
  }

  void _openProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProfileViewScreen()),
    );
  }

  Future<void> _showNotificationsSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Consumer<AppDataProvider>(
        builder: (ctx, data, _) {
          final items = data.notifications;
          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(ctx).height * 0.72,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Reminders & Notifications',
                            style: Theme.of(ctx).textTheme.titleLarge,
                          ),
                        ),
                        if (data.unreadNotificationsCount > 0)
                          TextButton(
                            onPressed: () => data.markAllNotificationsRead(),
                            child: const Text('Mark all read'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Text(
                          'You are all caught up!',
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: items.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) {
                            final n = items[i];
                            return Card(
                              color: n.read
                                  ? AppColors.surface
                                  : AppColors.primarySurface,
                              child: ListTile(
                                leading: Icon(
                                  n.type == 'event_reminder'
                                      ? Icons.alarm_rounded
                                      : Icons.campaign_rounded,
                                  color: n.read
                                      ? AppColors.textMuted
                                      : AppColors.primary,
                                ),
                                title: Text(
                                  n.title,
                                  style: TextStyle(
                                    fontWeight: n.read
                                        ? FontWeight.w600
                                        : FontWeight.w800,
                                  ),
                                ),
                                subtitle: Text(
                                  '${n.message}\n${DateFormat('MMM d, h:mm a').format(n.scheduledFor)}',
                                ),
                                isThreeLine: true,
                                trailing: n.read
                                    ? null
                                    : IconButton(
                                        tooltip: 'Mark read',
                                        icon: const Icon(
                                          Icons.check_circle_outline_rounded,
                                          color: AppColors.primaryDark,
                                        ),
                                        onPressed: () =>
                                            data.markNotificationRead(n.id),
                                      ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<AppDataProvider>();
    final senior = data.seniorProfile ?? auth.user;
    final firstName = senior?.firstName ?? 'Friend';
    final greetingText = data.serverGreeting ?? _greeting(firstName);
    final todayFormatted = DateFormat('EEEE, MMMM d').format(DateTime.now());

    final nextMed = data.nextMedication;
    final upcomingEvents = data.appointments
        .where((a) => !a.completed)
        .toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
    final announcements = data.announcements;
    final reminders = data.eventReminders;
    final unreadCount = data.unreadNotificationsCount;
    final latestHr = data.latestVital('heart_rate');
    final latestBp = data.latestVital('blood_pressure');
    final latestBg = data.latestVital('blood_glucose');
    final latestCheckin = data.latestCheckin;
    final totalMeds = data.medications.length;
    final takenMeds = data.takenMedicationCount;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 78,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greetingText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              todayFormatted,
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
                onPressed: () => _showNotificationsSheet(context),
                icon: const Icon(Icons.notifications_outlined, size: 28),
              ),
              if (unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: const BoxDecoration(
                      color: AppColors.sos,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                    child: Center(
                      child: Text(
                        unreadCount > 9 ? '9+' : '$unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (data.demoMode || data.isOfflineFallback)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: StatusBadge(
                label: data.demoMode ? 'Demo' : 'Offline',
                color: AppColors.amber,
                backgroundColor: AppColors.amberLight,
              ),
            )
          else
            IconButton(
              tooltip: 'Sync with server',
              onPressed: data.isSyncing
                  ? null
                  : () => data.syncAll(
                        isDemoMode: auth.isDemoMode,
                        fallbackUser: auth.user,
                      ),
              icon: data.isSyncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync_rounded),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => data.syncAll(
          isDemoMode: auth.isDemoMode,
          fallbackUser: auth.user,
        ),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            6,
            ResponsiveBreakpoints.horizontalPadding(context),
            32,
          ),
          children: [
            if (data.activeAlerts.isNotEmpty) ...[
              Card(
                color: AppColors.sosLight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_rounded,
                          color: AppColors.sos, size: 30),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${data.activeAlerts.length} Active Alert',
                              style: const TextStyle(
                                color: AppColors.sosDark,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              data.activeAlerts.first.message,
                              style: const TextStyle(color: AppColors.sosDark),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            data.resolveAlert(data.activeAlerts.first.id),
                        child: const Text('Resolve'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],

            // Quick Shortcuts: Calendar, Attendance, Profile
            const SectionHeader(title: 'Quick Shortcuts'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ShortcutCard(
                    icon: Icons.calendar_month_rounded,
                    color: AppColors.primary,
                    bgColor: AppColors.primaryLight,
                    label: 'Calendar',
                    subtitle: '${upcomingEvents.length} events',
                    onTap: () => onNavigateTab(3),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ShortcutCard(
                    icon: Icons.fact_check_rounded,
                    color: AppColors.sage,
                    bgColor: AppColors.sageLight,
                    label: 'Attendance',
                    subtitle: '${data.attendanceRate}% rate',
                    onTap: () => _openAttendance(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ShortcutCard(
                    icon: Icons.person_rounded,
                    color: AppColors.blue,
                    bgColor: AppColors.blueLight,
                    label: 'Profile',
                    subtitle: 'View / edit',
                    onTap: () => _openProfile(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            const SosBannerButton(),
            const SizedBox(height: 20),

            // Upcoming Event Reminders & Notifications
            SectionHeader(
              title: 'Event Reminders',
              actionLabel: unreadCount > 0 ? '$unreadCount new' : 'View all',
              onAction: () => _showNotificationsSheet(context),
            ),
            const SizedBox(height: 8),
            if (reminders.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No upcoming event reminders right now.'),
                ),
              )
            else
              ...reminders.take(2).map(
                    (rem) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        color: rem.read
                            ? AppColors.surface
                            : AppColors.primarySurface,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 6),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: rem.read
                                  ? AppColors.background
                                  : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.alarm_rounded,
                              color: rem.read
                                  ? AppColors.textMuted
                                  : AppColors.primaryDark,
                            ),
                          ),
                          title: Text(
                            rem.title,
                            style: TextStyle(
                              fontWeight: rem.read
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Text(
                            '${rem.message}\n${DateFormat('EEE, MMM d • h:mm a').format(rem.scheduledFor)}',
                          ),
                          isThreeLine: true,
                          trailing: rem.read
                              ? null
                              : IconButton(
                                  tooltip: 'Mark read',
                                  icon: const Icon(
                                    Icons.check_circle_outline_rounded,
                                    color: AppColors.primaryDark,
                                  ),
                                  onPressed: () =>
                                      data.markNotificationRead(rem.id),
                                ),
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 16),

            // Important Announcements
            SectionHeader(title: 'Important Announcements'),
            const SizedBox(height: 8),
            if (announcements.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No announcements posted yet.'),
                ),
              )
            else
              ...announcements.take(2).map(
                    (ann) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    ann.pinned
                                        ? Icons.push_pin_rounded
                                        : Icons.campaign_rounded,
                                    color: ann.priority == 'important'
                                        ? AppColors.amber
                                        : AppColors.primary,
                                    size: 22,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      ann.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: ann.category,
                                    color: ann.priority == 'important'
                                        ? AppColors.amber
                                        : AppColors.primaryDark,
                                    backgroundColor: ann.priority == 'important'
                                        ? AppColors.amberLight
                                        : AppColors.primaryLight,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                ann.message,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${ann.author} • ${DateFormat('MMM d').format(ann.createdAt)}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
            const SizedBox(height: 16),

            // Published Community Events (managed by Admins)
            SectionHeader(
              title: 'Community Events',
              actionLabel: 'See all',
              onAction: () => onNavigateTab(3),
            ),
            const SizedBox(height: 8),
            if (data.publishedEvents.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('No published community events right now.'),
                ),
              )
            else
              ...data.publishedEvents.take(2).map(
                    (ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CommunityEventCard(
                        event: ev,
                        onTap: () => onNavigateTab(3),
                      ),
                    ),
                  ),
            const SizedBox(height: 16),

            // Upcoming Events (personal schedule)
            SectionHeader(
              title: 'Upcoming Events',
              actionLabel: 'Calendar',
              onAction: () => onNavigateTab(3),
            ),
            const SizedBox(height: 8),
            if (upcomingEvents.isEmpty)
              EmptyStateCard(
                icon: Icons.event_available_rounded,
                title: 'No upcoming events',
                subtitle: 'Tap Calendar to add a visit or community activity.',
                actionLabel: 'Open Calendar',
                onAction: () => onNavigateTab(3),
              )
            else
              ...upcomingEvents.take(3).map(
                    (ev) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => onNavigateTab(3),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              children: [
                                Container(
                                  width: 56,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: AppColors.primaryLight),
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
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      Text(
                                        DateFormat('d').format(ev.dateTime),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryDark,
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
                                      if (ev.location.isNotEmpty)
                                        Text(
                                          ev.location,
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
            const SizedBox(height: 16),

            // Daily Wellness Check-in Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'How are you feeling today?',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (latestCheckin != null) ...[
                          const SizedBox(width: 8),
                          StatusBadge(
                            label: latestCheckin.mood == 'great'
                                ? 'Great'
                                : latestCheckin.mood == 'okay'
                                    ? 'Okay'
                                    : 'Need Help',
                            color: latestCheckin.mood == 'need_help'
                                ? AppColors.sos
                                : AppColors.sage,
                            backgroundColor: latestCheckin.mood == 'need_help'
                                ? AppColors.sosLight
                                : AppColors.sageLight,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _MoodButton(
                            emoji: '😊',
                            label: 'Great',
                            selected: latestCheckin?.mood == 'great',
                            color: AppColors.sage,
                            bgColor: AppColors.sageLight,
                            onTap: () => _submitMood(context, 'great', 'Great'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MoodButton(
                            emoji: '🙂',
                            label: 'Okay',
                            selected: latestCheckin?.mood == 'okay',
                            color: AppColors.amber,
                            bgColor: AppColors.amberLight,
                            onTap: () => _submitMood(context, 'okay', 'Okay'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _MoodButton(
                            emoji: '🆘',
                            label: 'Need Help',
                            selected: latestCheckin?.mood == 'need_help',
                            color: AppColors.sos,
                            bgColor: AppColors.sosLight,
                            onTap: () =>
                                _submitMood(context, 'need_help', 'Need Help'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Today's Medication
            SectionHeader(
              title: 'Today’s Medication',
              actionLabel: 'See all',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '$takenMeds of $totalMeds taken',
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        if (totalMeds > 0 && takenMeds == totalMeds) ...[
                          const SizedBox(width: 8),
                          const StatusBadge(
                            label: 'All done!',
                            color: AppColors.sage,
                            backgroundColor: AppColors.sageLight,
                            icon: Icons.check_circle_rounded,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: totalMeds == 0 ? 0 : takenMeds / totalMeds,
                        minHeight: 10,
                        backgroundColor: AppColors.primaryLight,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.primary,
                        ),
                      ),
                    ),
                    if (nextMed != null) ...[
                      const Divider(height: 26),
                      Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: parseHexColor(nextMed.colorHex)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              Icons.medication_rounded,
                              color: parseHexColor(nextMed.colorHex),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  nextMed.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${nextMed.dosage} • ${nextMed.timeOfDay} (${nextMed.scheduledTime})',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: nextMed.takenToday
                                ? AppColors.sage
                                : AppColors.primary,
                            minimumSize: const Size(0, 52),
                          ),
                          onPressed: () => data.toggleMedication(nextMed.id),
                          icon: Icon(
                            nextMed.takenToday
                                ? Icons.check_circle_rounded
                                : Icons.check_rounded,
                            size: 22,
                          ),
                          label: Text(
                            nextMed.takenToday
                                ? 'Marked Taken'
                                : 'Mark as Taken',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quick Vitals Snapshot
            SectionHeader(
              title: 'Health Snapshot',
              actionLabel: 'Details',
              onAction: () => onNavigateTab(2),
            ),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (context, constraints) {
                final cards = [
                  _VitalMiniCard(
                    icon: Icons.favorite_rounded,
                    color: AppColors.sos,
                    bgColor: AppColors.sosLight,
                    label: 'Heart Rate',
                    value: latestHr?.displayValue ?? '--',
                    unit: 'bpm',
                    onTap: () => onNavigateTab(2),
                  ),
                  _VitalMiniCard(
                    icon: Icons.monitor_heart_rounded,
                    color: AppColors.primary,
                    bgColor: AppColors.primaryLight,
                    label: 'Blood Press.',
                    value: latestBp?.displayValue ?? '--',
                    unit: 'mmHg',
                    onTap: () => onNavigateTab(2),
                  ),
                  _VitalMiniCard(
                    icon: Icons.water_drop_rounded,
                    color: AppColors.blue,
                    bgColor: AppColors.blueLight,
                    label: 'Blood Sugar',
                    value: latestBg?.displayValue ?? '--',
                    unit: 'mg/dL',
                    onTap: () => onNavigateTab(2),
                  ),
                ];

                if (constraints.maxWidth < 340) {
                  return Column(
                    children: [
                      cards[0],
                      const SizedBox(height: 10),
                      cards[1],
                      const SizedBox(height: 10),
                      cards[2],
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(child: cards[0]),
                    const SizedBox(width: 10),
                    Expanded(child: cards[1]),
                    const SizedBox(width: 10),
                    Expanded(child: cards[2]),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  const _ShortcutCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.label,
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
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

class _MoodButton extends StatelessWidget {
  final String emoji;
  final String label;
  final bool selected;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const _MoodButton({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? bgColor : AppColors.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? color : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VitalMiniCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bgColor;
  final String label;
  final String value;
  final String unit;
  final VoidCallback onTap;

  const _VitalMiniCard({
    required this.icon,
    required this.color,
    required this.bgColor,
    required this.label,
    required this.value,
    required this.unit,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 10),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 12,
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
