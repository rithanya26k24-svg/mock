import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';

class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  String _tab = 'events'; // events | members | records

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final eventReport = adminData.eventReport;
    final memberReport = adminData.memberReport;
    final records = adminData.attendanceRecords;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Reports')),
      body: RefreshIndicator(
        onRefresh: () => adminData.syncAll(isDemoMode: auth.isDemoMode),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            8,
            ResponsiveBreakpoints.horizontalPadding(context),
            36,
          ),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'events', label: Text('By Event')),
                ButtonSegment(value: 'members', label: Text('By Member')),
                ButtonSegment(value: 'records', label: Text('Records')),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
            const SizedBox(height: 18),
            if (_tab == 'events') ...[
              if (eventReport.isEmpty)
                const EmptyStateCard(
                  icon: Icons.event_note_outlined,
                  title: 'No event attendance yet',
                  subtitle: 'Event-wise RSVP counts appear here.',
                )
              else
                ...eventReport.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.eventTitle,
                                style: Theme.of(context).textTheme.titleMedium),
                            if (r.venue.isNotEmpty)
                              Text(r.venue,
                                  style: Theme.of(context).textTheme.bodyMedium),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                StatusBadge(
                                  label: '${r.going} Going',
                                  color: AppColors.sage,
                                  backgroundColor: AppColors.sageLight,
                                ),
                                StatusBadge(
                                  label: '${r.maybe} Maybe',
                                  color: AppColors.amber,
                                  backgroundColor: AppColors.amberLight,
                                ),
                                StatusBadge(
                                  label: '${r.notGoing} Not Going',
                                  color: AppColors.sos,
                                  backgroundColor: AppColors.sosLight,
                                ),
                                StatusBadge(
                                  label: '${r.availableSpots} left',
                                  color: AppColors.blue,
                                  backgroundColor: AppColors.blueLight,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ] else if (_tab == 'members') ...[
              if (memberReport.isEmpty)
                const EmptyStateCard(
                  icon: Icons.people_outline_rounded,
                  title: 'No member attendance yet',
                  subtitle: 'Member-wise participation rates appear here.',
                )
              else
                ...memberReport.map(
                  (m) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            '${m.attendanceRate}%',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        title: Text(m.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 16.5)),
                        subtitle: Text(
                          '${m.email}\n${m.going} going • ${m.maybe} maybe • ${m.notGoing} not going',
                        ),
                        isThreeLine: true,
                        trailing: StatusBadge(
                          label: m.active ? 'ACTIVE' : 'INACTIVE',
                          color: m.active ? AppColors.sage : AppColors.sos,
                          backgroundColor:
                              m.active ? AppColors.sageLight : AppColors.sosLight,
                        ),
                      ),
                    ),
                  ),
                ),
            ] else ...[
              if (records.isEmpty)
                const EmptyStateCard(
                  icon: Icons.fact_check_outlined,
                  title: 'No attendance records',
                  subtitle: 'All member RSVP responses will appear here.',
                )
              else
                ...records.map((r) {
                  final st = AttendanceRecord.normalizeStatus(r.status);
                  final color = st == 'going'
                      ? AppColors.sage
                      : st == 'maybe'
                          ? AppColors.amber
                          : AppColors.sos;
                  final bg = st == 'going'
                      ? AppColors.sageLight
                      : st == 'maybe'
                          ? AppColors.amberLight
                          : AppColors.sosLight;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        title: Text(r.eventTitle,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(
                          '${r.userName.isNotEmpty ? '${r.userName} • ' : ''}${r.date}',
                        ),
                        trailing: StatusBadge(
                          label: st == 'going'
                              ? 'GOING'
                              : st == 'maybe'
                                  ? 'MAYBE'
                                  : 'NOT GOING',
                          color: color,
                          backgroundColor: bg,
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }
}
