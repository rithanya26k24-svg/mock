import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/models.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';

class AdminVenuesScreen extends StatelessWidget {
  const AdminVenuesScreen({super.key});

  Future<void> _showVenueSheet(
    BuildContext context, {
    VenueItem? existing,
  }) async {
    final isEdit = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');
    final cityCtrl = TextEditingController(text: existing?.city ?? '');
    final capCtrl =
        TextEditingController(text: (existing?.capacity ?? 50).toString());
    final notesCtrl = TextEditingController(text: existing?.notes ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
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
              Text(isEdit ? 'Edit Venue' : 'Add Venue',
                  style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Venue Name',
                  hintText: 'e.g. Oakridge Community Hall',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addrCtrl,
                decoration: const InputDecoration(
                  labelText: 'Street Address',
                  hintText: 'e.g. 210 Oakridge Avenue',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: cityCtrl,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: capCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Capacity'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Location & Accessibility Notes',
                  hintText: 'e.g. Wheelchair ramp, free parking',
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.violet,
                ),
                onPressed: () async {
                  if (nameCtrl.text.trim().isEmpty ||
                      addrCtrl.text.trim().isEmpty) {
                    return;
                  }
                  final err = await context.read<AdminDataProvider>().saveVenue(
                        id: existing?.id,
                        name: nameCtrl.text.trim(),
                        address: addrCtrl.text.trim(),
                        city: cityCtrl.text.trim(),
                        notes: notesCtrl.text.trim(),
                        capacity: int.tryParse(capCtrl.text.trim()) ?? 50,
                      );
                  if (!ctx.mounted) return;
                  Navigator.of(ctx).pop();
                  if (err != null && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          backgroundColor: AppColors.sosDark,
                          content: Text(err)),
                    );
                  }
                },
                icon: const Icon(Icons.save_rounded),
                label: Text(isEdit ? 'Save Venue' : 'Add Venue'),
              ),
            ],
          ),
        ),
      ),
    );

    nameCtrl.dispose();
    addrCtrl.dispose();
    cityCtrl.dispose();
    capCtrl.dispose();
    notesCtrl.dispose();
  }

  Future<void> _openMaps(BuildContext context, VenueItem venue) async {
    final uri = Uri.parse(venue.effectiveMapUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open maps on this device.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final venues = adminData.venues;

    return Scaffold(
      appBar: AppBar(title: const Text('Venue Management')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-admin-venue',
        backgroundColor: AppColors.violet,
        foregroundColor: Colors.white,
        onPressed: () => _showVenueSheet(context),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text('Add Venue'),
      ),
      body: RefreshIndicator(
        onRefresh: () => adminData.syncAll(isDemoMode: auth.isDemoMode),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            8,
            ResponsiveBreakpoints.horizontalPadding(context),
            96,
          ),
          children: [
            if (venues.isEmpty)
              EmptyStateCard(
                icon: Icons.location_city_rounded,
                title: 'No venues added yet',
                subtitle: 'Add community halls, clinics, and event addresses.',
                actionLabel: 'Add Venue',
                onAction: () => _showVenueSheet(context),
              )
            else
              ...venues.map(
                (v) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: AppColors.violetLight,
                                child: Icon(Icons.location_on_rounded,
                                    color: AppColors.violet),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(v.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium),
                                    Text(v.fullAddress,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (val) {
                                  if (val == 'edit') {
                                    _showVenueSheet(context, existing: v);
                                  } else if (val == 'delete') {
                                    adminData.deleteVenue(v.id);
                                  }
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                      value: 'edit', child: Text('Edit Venue')),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete',
                                        style: TextStyle(color: AppColors.sos)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          StatusBadge(
                            label: 'Capacity: ${v.capacity}',
                            color: AppColors.blue,
                            backgroundColor: AppColors.blueLight,
                            icon: Icons.people_outline_rounded,
                          ),
                          if (v.notes.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(v.notes,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ],
                          const SizedBox(height: 10),
                          OutlinedButton.icon(
                            onPressed: () => _openMaps(context, v),
                            icon: const Icon(Icons.map_rounded, size: 18),
                            label: const Text('Open in Maps'),
                          ),
                        ],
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
