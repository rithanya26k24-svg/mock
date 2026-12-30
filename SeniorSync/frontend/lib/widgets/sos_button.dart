import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_data_provider.dart';
import '../theme/app_theme.dart';

Future<void> showSosDialog(BuildContext context) async {
  final data = context.read<AppDataProvider>();
  final primaryContact = data.contacts.isNotEmpty ? data.contacts.first : null;

  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.sosLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emergency_rounded,
                color: AppColors.sos, size: 28),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Emergency SOS',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This will immediately notify your emergency family contacts and record an active SOS alert in SeniorSync.',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
          if (primaryContact != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const Icon(Icons.person_rounded, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          primaryContact.name,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          '${primaryContact.relationship} • ${primaryContact.phone}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.sos,
            foregroundColor: Colors.white,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          icon: const Icon(Icons.warning_amber_rounded),
          label: const Text('Send SOS Alert'),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) return;

  final notified = await data.triggerSosAlert();
  if (!context.mounted) return;

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      backgroundColor: AppColors.sosDark,
      content: Text(
        'SOS Alert sent to $notified emergency contact${notified == 1 ? '' : 's'}.',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      action: primaryContact != null
          ? SnackBarAction(
              label: 'CALL',
              textColor: Colors.white,
              onPressed: () async {
                final uri = Uri(scheme: 'tel', path: primaryContact.phone);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                }
              },
            )
          : null,
    ),
  );
}

class SosBannerButton extends StatelessWidget {
  const SosBannerButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sos,
      borderRadius: BorderRadius.circular(18),
      elevation: 1,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => showSosDialog(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emergency_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Emergency SOS',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Tap to alert family & caregivers right away',
                      style: TextStyle(
                        color: Color(0xFFFEE2E2),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
