import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';
import '../widgets/sos_button.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({super.key, required this.onNavigateTab});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _submitMood(BuildContext context, String mood, String label) async {
    final data = context.read<AppDataProvider>();
    await data.submitCheckin(
      mood,
      note: 'Checked in as "$label" from Today screen.',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: mood == 'need_help' ? AppColors.sosDark : AppColors.sage,
        content: Text(
          mood == 'need_help'
              ? 'We notified your family that you need assistance.'
              : 'Daily check-in shared with your family!',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<AppDataProvider>();
    final senior = data.seniorProfile ?? auth.user;
    final firstName = senior?.firstName ?? 'Friend';
    final todayFormatted = DateFormat('EEEE, MMMM d').format(DateTime.now());

    final nextMed = data.nextMedication;
    final nextAppt = data.nextAppointment;
    final latestHr = data.latestVital('heart_rate');
    final latestBp = data.latestVital('blood_pressure');
    final latestBg = data.latestVital('blood_glucose');
    final latestCheckin = data.latestCheckin;
    final totalMeds = data.medications.length;
    final takenMeds = data.takenMedicationCount;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_greeting()}, $firstName',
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
        toolbarHeight: 78,
        actions: [
          if (data.demoMode || data.isOfflineFallback)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: StatusBadge(
                label: data.demoMode ? 'Demo' : 'Offline',
                color: AppColors.amber,
                backgroundColor: AppColors.amberLight,
                icon: Icons.cloud_off_rounded,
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
            if (auth.user?.role == 'caregiver' && senior != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.blueLight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.family_restroom_rounded,
                        color: AppColors.blue),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Caregiver View — Synced with ${senior.name}',
                        style: const TextStyle(
                          color: AppColors.blue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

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

            const SosBannerButton(),
            const SizedBox(height: 18),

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

            // Medication Progress & Next Reminder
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
                              fontSize: 16,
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
                          nextMed.takenToday ? 'Marked Taken' : 'Mark as Taken',
                        ),
                      ),
                    ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quick Vitals Snapshot (responsive: 2 cols on compact phones, 3 cols on standard+)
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
            const SizedBox(height: 20),

            // Next Appointment Preview
            SectionHeader(
              title: 'Coming Up',
              actionLabel: 'Schedule',
              onAction: () => onNavigateTab(3),
            ),
            const SizedBox(height: 8),
            if (nextAppt != null)
              Card(
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => onNavigateTab(3),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primaryLight),
                          ),
                          child: Column(
                            children: [
                              Text(
                                DateFormat('MMM').format(nextAppt.dateTime).toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              Text(
                                DateFormat('d').format(nextAppt.dateTime),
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nextAppt.title,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${nextAppt.provider} • ${DateFormat('h:mm a').format(nextAppt.dateTime)}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              if (nextAppt.location.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  nextAppt.location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
              )
            else
              EmptyStateCard(
                icon: Icons.event_available_rounded,
                title: 'No upcoming appointments',
                subtitle: 'Tap Schedule to add a doctor visit or family plan.',
                actionLabel: 'Open Schedule',
                onAction: () => onNavigateTab(3),
              ),
          ],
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
        borderRadius: BorderRadius.circular(18),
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
                  fontSize: 12,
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
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                unit,
                style: const TextStyle(
                  fontSize: 11.5,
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
