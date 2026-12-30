import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_data_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';

class AttendanceScreen extends StatelessWidget {
  const AttendanceScreen({super.key});

  Future<void> _recordToday(BuildContext context, String status) async {
    final data = context.read<AppDataProvider>();
    await data.markAttendance(
      eventTitle: 'Daily Wellness Check-In',
      status: status,
      note: status == 'present'
          ? 'Checked in from SeniorSync Attendance.'
          : 'Marked excused for today.',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: status == 'present' ? AppColors.sage : AppColors.amber,
        content: Text(
          status == 'present'
              ? 'Attendance recorded as Present for today!'
              : 'Today marked as Excused.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<AppDataProvider>();
    final records = data.attendance;
    final rate = data.attendanceRate;
    final presentCount = data.attendancePresentCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance')),
      body: RefreshIndicator(
        onRefresh: () => data.syncAll(
          isDemoMode: auth.isDemoMode,
          fallbackUser: auth.user,
        ),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            8,
            ResponsiveBreakpoints.horizontalPadding(context),
            32,
          ),
          children: [
            Card(
              color: AppColors.primarySurface,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    SizedBox(
                      width: 68,
                      height: 68,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: rate / 100.0,
                            strokeWidth: 7.5,
                            backgroundColor: AppColors.primaryLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                          Center(
                            child: Text(
                              '$rate%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Attendance Rate',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$presentCount of ${records.length} sessions attended',
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Today • ${DateFormat('EEEE, MMM d').format(DateTime.now())}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap below to record your attendance for today’s check-in.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.sage,
                            ),
                            onPressed: () => _recordToday(context, 'present'),
                            icon: const Icon(Icons.check_circle_rounded),
                            label: const Text('Mark Present'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _recordToday(context, 'excused'),
                            icon: const Icon(Icons.event_busy_rounded),
                            label: const Text('Excused'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('Recent History',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            if (records.isEmpty)
              const EmptyStateCard(
                icon: Icons.fact_check_outlined,
                title: 'No attendance records yet',
                subtitle: 'Check in above to start tracking your participation.',
              )
            else
              ...records.map((r) {
                final isPresent = r.status == 'present';
                final isExcused = r.status == 'excused';
                final color = isPresent
                    ? AppColors.sage
                    : isExcused
                        ? AppColors.amber
                        : AppColors.sos;
                final bg = isPresent
                    ? AppColors.sageLight
                    : isExcused
                        ? AppColors.amberLight
                        : AppColors.sosLight;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: bg,
                        child: Icon(
                          isPresent
                              ? Icons.check_rounded
                              : isExcused
                                  ? Icons.schedule_rounded
                                  : Icons.close_rounded,
                          color: color,
                        ),
                      ),
                      title: Text(
                        r.eventTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 16.5,
                        ),
                      ),
                      subtitle: Text(
                        '${r.date}${r.note.isNotEmpty ? ' • ${r.note}' : ''}',
                      ),
                      trailing: StatusBadge(
                        label: r.status.toUpperCase(),
                        color: color,
                        backgroundColor: bg,
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
