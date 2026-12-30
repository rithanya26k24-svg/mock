import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  String _filter = 'all'; // all | active | resolved

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final alerts = adminData.alerts.where((a) {
      if (_filter == 'all') return true;
      return a.status == _filter;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('System Alerts')),
      body: RefreshIndicator(
        onRefresh: () => adminData.syncAll(isDemoMode: auth.isDemoMode),
        child: ResponsiveScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveBreakpoints.horizontalPadding(context),
            8,
            ResponsiveBreakpoints.horizontalPadding(context),
            32,
          ),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _filter == 'all',
                  onSelected: (_) => setState(() => _filter = 'all'),
                ),
                ChoiceChip(
                  label: const Text('Active'),
                  selected: _filter == 'active',
                  onSelected: (_) => setState(() => _filter = 'active'),
                ),
                ChoiceChip(
                  label: const Text('Resolved'),
                  selected: _filter == 'resolved',
                  onSelected: (_) => setState(() => _filter = 'resolved'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (alerts.isEmpty)
              const EmptyStateCard(
                icon: Icons.verified_user_outlined,
                title: 'No alerts in this view',
                subtitle: 'Emergency SOS and check-in requests appear here.',
              )
            else
              ...alerts.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                a.status == 'active'
                                    ? Icons.emergency_rounded
                                    : Icons.check_circle_rounded,
                                color: a.status == 'active'
                                    ? AppColors.sos
                                    : AppColors.sage,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  a.type == 'sos'
                                      ? 'Emergency SOS'
                                      : 'Help Check-In',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(
                                label: a.status.toUpperCase(),
                                color: a.status == 'active'
                                    ? AppColors.sos
                                    : AppColors.sage,
                                backgroundColor: a.status == 'active'
                                    ? AppColors.sosLight
                                    : AppColors.sageLight,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            a.message,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            DateFormat('MMM d, y • h:mm a').format(a.createdAt),
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (a.status == 'active') ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.sage,
                                ),
                                onPressed: () => adminData.resolveAlert(a.id),
                                icon: const Icon(Icons.done_all_rounded),
                                label: const Text('Mark Resolved'),
                              ),
                            ),
                          ],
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
