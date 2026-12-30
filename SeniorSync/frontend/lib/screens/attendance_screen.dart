import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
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
      note: 'Updated from Attendance History.',
    );
    if (!context.mounted) return;
    final label = status == 'going'
        ? 'Going'
        : status == 'maybe'
            ? 'Maybe'
            : 'Not Going';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: status == 'going'
            ? AppColors.sage
            : status == 'maybe'
                ? AppColors.amber
                : AppColors.sosDark,
        content: Text('Today’s attendance saved as $label.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final data = context.watch<AppDataProvider>();
    final records = data.attendance;
    final rate = data.attendanceRate;
    final goingCount = records
        .where((r) => AttendanceRecord.normalizeStatus(r.status) == 'going')
        .length;
    final maybeCount = records
        .where((r) => AttendanceRecord.normalizeStatus(r.status) == 'maybe')
        .length;
    final notGoingCount = records
        .where((r) => AttendanceRecord.normalizeStatus(r.status) == 'not_going')
        .length;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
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
                          const SizedBox(height: 4),
                          Text(
                            '$goingCount going • $maybeCount maybe • $notGoingCount not going',
                            style: const TextStyle(
                              fontSize: 14.5,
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
                      'Select your response for today’s check-in:',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.sage,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            onPressed: () => _recordToday(context, 'going'),
                            child: const Text('Going'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            onPressed: () => _recordToday(context, 'maybe'),
                            child: const Text('Maybe'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.sosDark,
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                            ),
                            onPressed: () => _recordToday(context, 'not_going'),
                            child: const Text('Not Going'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text('Previous Events & Responses',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 10),
            if (records.isEmpty)
              const EmptyStateCard(
                icon: Icons.fact_check_outlined,
                title: 'No attendance records yet',
                subtitle: 'RSVP to an event or check in above to get started.',
              )
            else
              ...records.map((r) {
                final st = AttendanceRecord.normalizeStatus(r.status);
                final isGoing = st == 'going';
                final isMaybe = st == 'maybe';
                final color = isGoing
                    ? AppColors.sage
                    : isMaybe
                        ? AppColors.amber
                        : AppColors.sos;
                final bg = isGoing
                    ? AppColors.sageLight
                    : isMaybe
                        ? AppColors.amberLight
                        : AppColors.sosLight;
                final label = isGoing
                    ? 'GOING'
                    : isMaybe
                        ? 'MAYBE'
                        : 'NOT GOING';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: bg,
                        child: Icon(
                          isGoing
                              ? Icons.check_rounded
                              : isMaybe
                                  ? Icons.help_outline_rounded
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
                        '${r.date}${r.venue.isNotEmpty ? ' • ${r.venue}' : ''}${r.note.isNotEmpty ? '\n${r.note}' : ''}',
                      ),
                      isThreeLine: r.note.isNotEmpty,
                      trailing: StatusBadge(
                        label: label,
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
