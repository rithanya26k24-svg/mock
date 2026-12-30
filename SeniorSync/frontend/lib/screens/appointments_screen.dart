import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/event_card.dart';
import '../widgets/responsive_layout.dart';
import 'event_detail_screen.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _eventFilter = 'all'; // all | upcoming | available | past

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showAddAppointmentSheet(BuildContext context) async {
    final titleCtrl = TextEditingController();
    final providerCtrl = TextEditingController();
    final specialtyCtrl = TextEditingController(text: 'Primary Care');
    final locationCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay pickedTime = const TimeOfDay(hour: 10, minute: 0);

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
                  'New Appointment',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Cardiology Checkup',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: providerCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Doctor or Family Member',
                    hintText: 'e.g. Dr. Elena Patel',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: specialtyCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Category / Specialty',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    hintText: 'e.g. Bayview Health Center',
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
                                .subtract(const Duration(days: 1)),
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
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    if (titleCtrl.text.trim().isEmpty) return;
                    final combined = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      pickedTime.hour,
                      pickedTime.minute,
                    );
                    await context.read<AppDataProvider>().addAppointment(
                          title: titleCtrl.text.trim(),
                          provider: providerCtrl.text.trim().isEmpty
                              ? 'Healthcare Provider'
                              : providerCtrl.text.trim(),
                          specialty: specialtyCtrl.text.trim().isEmpty
                              ? 'General'
                              : specialtyCtrl.text.trim(),
                          location: locationCtrl.text.trim(),
                          dateTime: combined,
                          notes: notesCtrl.text.trim(),
                        );
                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Save Appointment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    titleCtrl.dispose();
    providerCtrl.dispose();
    specialtyCtrl.dispose();
    locationCtrl.dispose();
    notesCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<AppDataProvider>();
    final now = DateTime.now();

    final filteredEvents = data.publishedEvents.where((ev) {
      final matchesQ = _query.isEmpty ||
          ev.title.toLowerCase().contains(_query) ||
          ev.description.toLowerCase().contains(_query) ||
          ev.venue.toLowerCase().contains(_query);
      if (!matchesQ) return false;
      if (_eventFilter == 'upcoming') {
        return !ev.completed && ev.dateTime.isAfter(now);
      }
      if (_eventFilter == 'available') {
        return !ev.completed && ev.availableSpots > 0;
      }
      if (_eventFilter == 'past') {
        return ev.completed || ev.dateTime.isBefore(now);
      }
      return true;
    }).toList();

    final upcoming = data.appointments.where((a) => !a.completed).toList();
    final completed = data.appointments.where((a) => a.completed).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Schedule & Events')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-add-visit',
        onPressed: () => _showAddAppointmentSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Visit'),
      ),
      body: ResponsiveScrollView(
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
            decoration: InputDecoration(
              labelText: 'Search events by title, venue, or keyword',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              ChoiceChip(
                label: const Text('All'),
                selected: _eventFilter == 'all',
                onSelected: (_) => setState(() => _eventFilter = 'all'),
              ),
              ChoiceChip(
                label: const Text('Upcoming'),
                selected: _eventFilter == 'upcoming',
                onSelected: (_) => setState(() => _eventFilter = 'upcoming'),
              ),
              ChoiceChip(
                label: const Text('Available'),
                selected: _eventFilter == 'available',
                onSelected: (_) => setState(() => _eventFilter = 'available'),
              ),
              ChoiceChip(
                label: const Text('Past'),
                selected: _eventFilter == 'past',
                onSelected: (_) => setState(() => _eventFilter = 'past'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Published Community Events',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          if (filteredEvents.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('No events match your current search or filter.'),
              ),
            )
          else
            ...filteredEvents.map(
              (ev) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: CommunityEventCard(
                  event: ev,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => EventDetailScreen(event: ev),
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          if (upcoming.isEmpty && completed.isEmpty)
            EmptyStateCard(
              icon: Icons.calendar_month_outlined,
              title: 'No personal appointments yet',
              subtitle:
                  'Add doctor checkups, lab visits, or family lunch plans.',
              actionLabel: 'Add Appointment',
              onAction: () => _showAddAppointmentSheet(context),
            )
          else ...[
            if (upcoming.isNotEmpty) ...[
              Text('Upcoming', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              ...upcoming.map((a) => _AppointmentCard(appt: a)),
            ],
            if (completed.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text('Completed',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 10),
              ...completed.map((a) => _AppointmentCard(appt: a)),
            ],
          ],
        ],
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  final AppointmentItem appt;

  const _AppointmentCard({required this.appt});

  @override
  Widget build(BuildContext context) {
    final isFamily = appt.specialty.toLowerCase().contains('family');
    final accent = isFamily ? AppColors.amber : AppColors.primary;
    final bg = isFamily ? AppColors.amberLight : AppColors.primarySurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 58,
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: appt.completed ? AppColors.background : bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('MMM').format(appt.dateTime).toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: appt.completed ? AppColors.textMuted : accent,
                      ),
                    ),
                    Text(
                      DateFormat('d').format(appt.dateTime),
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: appt.completed ? AppColors.textMuted : accent,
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            appt.title,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              decoration: appt.completed
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: appt.completed
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (val) {
                            final d = context.read<AppDataProvider>();
                            if (val == 'toggle') {
                              d.toggleAppointmentCompleted(appt.id);
                            } else if (val == 'delete') {
                              d.deleteAppointment(appt.id);
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(appt.completed
                                  ? 'Mark Upcoming'
                                  : 'Mark Completed'),
                            ),
                            const PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete',
                                  style: TextStyle(color: AppColors.sos)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Text(
                      '${appt.provider} • ${DateFormat('EEE, h:mm a').format(appt.dateTime)}',
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (appt.location.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 16, color: AppColors.textMuted),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              appt.location,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (appt.notes.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        appt.notes,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
