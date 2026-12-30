import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';

class EventDetailScreen extends StatefulWidget {
  final CommunityEvent event;

  const EventDetailScreen({super.key, required this.event});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late CommunityEvent _event;
  bool _loading = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _event = widget.event;
    _refreshFromBackend();
  }

  Future<void> _refreshFromBackend() async {
    setState(() => _loading = true);
    final fresh =
        await context.read<AppDataProvider>().fetchEventDetail(_event.id);
    if (mounted) {
      setState(() {
        if (fresh != null) _event = fresh;
        _loading = false;
      });
    }
  }

  Future<void> _respond(String status) async {
    setState(() => _submitting = true);
    final provider = context.read<AppDataProvider>();
    final err = await provider.submitEventRsvp(event: _event, status: status);
    final updated = provider.publishedEvents
        .where((e) => e.id == _event.id)
        .firstOrNull;
    if (!mounted) return;
    setState(() {
      if (updated != null) _event = updated;
      _submitting = false;
    });

    final label = status == 'going'
        ? 'Going'
        : status == 'maybe'
            ? 'Maybe'
            : 'Not Going';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: err != null ? AppColors.sosDark : AppColors.sage,
        content: Text(err ?? 'Attendance updated: $label'),
      ),
    );
  }

  Future<void> _openInMaps() async {
    final uri = Uri.parse(_event.effectiveMapUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ev = _event;
    final hasImage = ev.imageUrl.trim().isNotEmpty;
    final fillRatio =
        ev.capacity <= 0 ? 0.0 : (ev.goingCount / ev.capacity).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            tooltip: 'Refresh event',
            onPressed: _loading ? null : _refreshFromBackend,
            icon: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshFromBackend,
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            6,
            ResponsiveBreakpoints.horizontalPadding(context),
            36,
          ),
          children: [
            // Hero Image Banner
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                height: 200,
                child: hasImage
                    ? Image.network(
                        ev.imageUrl.trim(),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => _BannerFallback(
                          category: ev.specialty,
                        ),
                      )
                    : _BannerFallback(category: ev.specialty),
              ),
            ),
            const SizedBox(height: 18),

            // Title & Badges
            Text(
              ev.title,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                StatusBadge(
                  label: DateFormat('EEE, MMM d, y • h:mm a')
                      .format(ev.dateTime),
                  color: AppColors.primaryDark,
                  backgroundColor: AppColors.primaryLight,
                  icon: Icons.schedule_rounded,
                ),
                StatusBadge(
                  label: ev.availableSpots > 0
                      ? '${ev.availableSpots} spots left'
                      : 'Full',
                  color: ev.availableSpots > 0 ? AppColors.sage : AppColors.sos,
                  backgroundColor: ev.availableSpots > 0
                      ? AppColors.sageLight
                      : AppColors.sosLight,
                  icon: Icons.event_seat_rounded,
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Attendance Response Card (Going / Maybe / Not Going)
            Card(
              color: AppColors.primarySurface,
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
                            'Your Attendance Response',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (ev.myResponse != null)
                          StatusBadge(
                            label: ev.myResponse == 'going'
                                ? 'Going'
                                : ev.myResponse == 'maybe'
                                    ? 'Maybe'
                                    : 'Not Going',
                            color: ev.myResponse == 'going'
                                ? AppColors.sage
                                : ev.myResponse == 'maybe'
                                    ? AppColors.amber
                                    : AppColors.sos,
                            backgroundColor: ev.myResponse == 'going'
                                ? AppColors.sageLight
                                : ev.myResponse == 'maybe'
                                    ? AppColors.amberLight
                                    : AppColors.sosLight,
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _RsvpButton(
                            label: 'Going',
                            icon: Icons.check_circle_rounded,
                            selected: ev.myResponse == 'going',
                            color: AppColors.sage,
                            bgColor: AppColors.sageLight,
                            enabled: !_submitting,
                            onTap: () => _respond('going'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _RsvpButton(
                            label: 'Maybe',
                            icon: Icons.help_rounded,
                            selected: ev.myResponse == 'maybe',
                            color: AppColors.amber,
                            bgColor: AppColors.amberLight,
                            enabled: !_submitting,
                            onTap: () => _respond('maybe'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _RsvpButton(
                            label: 'Not Going',
                            icon: Icons.cancel_rounded,
                            selected: ev.myResponse == 'not_going',
                            color: AppColors.sos,
                            bgColor: AppColors.sosLight,
                            enabled: !_submitting,
                            onTap: () => _respond('not_going'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Registration & Capacity Details
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Registration & Capacity',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: fillRatio,
                        minHeight: 10,
                        backgroundColor: AppColors.primaryLight,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          ev.availableSpots == 0
                              ? AppColors.sos
                              : AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${ev.goingCount} going • ${ev.maybeCount} maybe • ${ev.notGoingCount} not going',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Capacity: ${ev.capacity} total (${ev.availableSpots} spots available)',
                      style: const TextStyle(
                        fontSize: 14.5,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('About This Event',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(
                      ev.description.isNotEmpty
                          ? ev.description
                          : 'No additional description provided.',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Organizer: ${ev.provider}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Venue Information + Open in Maps
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Venue & Directions',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.location_on_rounded,
                            color: AppColors.primary, size: 26),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.venue.isNotEmpty
                                    ? ev.venue
                                    : 'Venue to be announced',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (ev.venueAddress.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(ev.venueAddress,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium),
                              ],
                              if (ev.venueNotes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  ev.venueNotes,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (ev.venue.isNotEmpty || ev.venueAddress.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _openInMaps,
                        icon: const Icon(Icons.map_rounded),
                        label: const Text('Open in Maps'),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RsvpButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final Color bgColor;
  final bool enabled;
  final VoidCallback onTap;

  const _RsvpButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.bgColor,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? bgColor : AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? color : AppColors.border,
              width: selected ? 2.2 : 1.1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? color : AppColors.textSecondary, size: 24),
              const SizedBox(height: 5),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? color : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerFallback extends StatelessWidget {
  final String category;

  const _BannerFallback({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(20),
      alignment: Alignment.bottomLeft,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              category,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(
            Icons.event_available_rounded,
            size: 62,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }
}
