import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

/// Shared responsive card displaying a published or admin-managed community event
/// with optional image banner, venue, capacity, description, and actions.
class CommunityEventCard extends StatelessWidget {
  final CommunityEvent event;
  final bool showPublishBadge;
  final VoidCallback? onTap;
  final Widget? trailing;

  const CommunityEventCard({
    super.key,
    required this.event,
    this.showPublishBadge = false,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = event.imageUrl.trim().isNotEmpty;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Event image banner (with graceful fallback when empty or offline)
            SizedBox(
              height: 138,
              child: hasImage
                  ? Image.network(
                      event.imageUrl.trim(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _PlaceholderBanner(
                        category: event.specialty,
                        completed: event.completed,
                      ),
                    )
                  : _PlaceholderBanner(
                      category: event.specialty,
                      completed: event.completed,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          event.title,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            decoration: event.completed
                                ? TextDecoration.lineThrough
                                : null,
                            color: event.completed
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                      ?trailing,
                    ],
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusBadge(
                        label: DateFormat('MMM d • h:mm a')
                            .format(event.dateTime),
                        color: AppColors.primaryDark,
                        backgroundColor: AppColors.primaryLight,
                        icon: Icons.schedule_rounded,
                      ),
                      StatusBadge(
                        label: 'Capacity: ${event.capacity}',
                        color: AppColors.blue,
                        backgroundColor: AppColors.blueLight,
                        icon: Icons.people_outline_rounded,
                      ),
                      if (showPublishBadge)
                        StatusBadge(
                          label: event.published ? 'PUBLISHED' : 'DRAFT',
                          color: event.published
                              ? AppColors.sage
                              : AppColors.amber,
                          backgroundColor: event.published
                              ? AppColors.sageLight
                              : AppColors.amberLight,
                        ),
                    ],
                  ),
                  if (event.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      event.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                  if (event.venue.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 18, color: AppColors.textSecondary),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            event.venue,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaceholderBanner extends StatelessWidget {
  final String category;
  final bool completed;

  const _PlaceholderBanner({
    required this.category,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: completed
              ? const [Color(0xFF9CA3AF), Color(0xFF6B7280)]
              : const [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              category,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(
            Icons.event_available_rounded,
            size: 46,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }
}
