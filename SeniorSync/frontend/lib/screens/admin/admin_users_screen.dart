import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../providers/admin_data_provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/responsive_layout.dart';
import '../profile_edit_screen.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String _statusFilter = 'all'; // all | active | inactive | admin

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _editMemberProfile(UserProfile target) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileEditScreen(
          initialUser: target,
          isAdminEditing: true,
        ),
      ),
    );
  }

  Future<void> _toggleActive(UserProfile target) async {
    final nextActive = !target.active;
    final err = await context
        .read<AdminDataProvider>()
        .toggleMemberActive(target.id, nextActive);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: err != null
            ? AppColors.sosDark
            : nextActive
                ? AppColors.sage
                : AppColors.amber,
        content: Text(
          err ??
              (nextActive
                  ? '${target.name} reactivated.'
                  : '${target.name} deactivated.'),
        ),
      ),
    );
  }

  Future<void> _toggleRole(UserProfile target) async {
    final nextRole = target.isAdmin ? 'user' : 'admin';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(nextRole == 'admin' ? 'Promote to Admin?' : 'Remove Admin Role?'),
        content: Text(
          nextRole == 'admin'
              ? 'Grant administrator privileges to ${target.name} (${target.email})?'
              : 'Change ${target.name} back to a standard User account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  nextRole == 'admin' ? AppColors.violet : AppColors.primary,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(nextRole == 'admin' ? 'Make Admin' : 'Make User'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final err = await context
        .read<AdminDataProvider>()
        .updateUserRole(target.id, nextRole);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: err != null ? AppColors.sosDark : AppColors.sage,
        content: Text(
          err ?? '${target.name} is now ${nextRole.toUpperCase()}.',
        ),
      ),
    );
  }

  Future<void> _deleteUser(UserProfile target) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User Account?'),
        content: Text(
          'Permanently remove ${target.name} (${target.email}) from SeniorSync?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.sos),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final err = await context.read<AdminDataProvider>().deleteUser(target.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: err != null ? AppColors.sosDark : AppColors.primaryDark,
        content: Text(err ?? 'Removed ${target.name}.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final adminData = context.watch<AdminDataProvider>();
    final filtered = adminData.users.where((u) {
      if (_statusFilter == 'active' && !u.active) return false;
      if (_statusFilter == 'inactive' && u.active) return false;
      if (_statusFilter == 'admin' && !u.isAdmin) return false;
      if (_query.isEmpty) return true;
      return u.name.toLowerCase().contains(_query) ||
          u.email.toLowerCase().contains(_query) ||
          u.phone.toLowerCase().contains(_query) ||
          u.role.toLowerCase().contains(_query);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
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
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                labelText: 'Search users by name, email, or role',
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
                  selected: _statusFilter == 'all',
                  onSelected: (_) => setState(() => _statusFilter = 'all'),
                ),
                ChoiceChip(
                  label: const Text('Active'),
                  selected: _statusFilter == 'active',
                  onSelected: (_) => setState(() => _statusFilter = 'active'),
                ),
                ChoiceChip(
                  label: const Text('Inactive'),
                  selected: _statusFilter == 'inactive',
                  onSelected: (_) => setState(() => _statusFilter = 'inactive'),
                ),
                ChoiceChip(
                  label: const Text('Admins'),
                  selected: _statusFilter == 'admin',
                  onSelected: (_) => setState(() => _statusFilter = 'admin'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              const EmptyStateCard(
                icon: Icons.person_search_rounded,
                title: 'No matching users',
                subtitle: 'Try a different search term or pull to refresh.',
              )
            else
              ...filtered.map((user) {
                final isSelf = user.id == auth.user?.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => _editMemberProfile(user),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: user.isAdmin
                                  ? AppColors.violetLight
                                  : AppColors.primaryLight,
                              child: Icon(
                                user.isAdmin
                                    ? Icons.admin_panel_settings_rounded
                                    : Icons.person_rounded,
                                color: user.isAdmin
                                    ? AppColors.violet
                                    : AppColors.primaryDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        user.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 17,
                                        ),
                                      ),
                                      StatusBadge(
                                        label: user.isAdmin ? 'ADMIN' : 'USER',
                                        color: user.isAdmin
                                            ? AppColors.violet
                                            : AppColors.primaryDark,
                                        backgroundColor: user.isAdmin
                                            ? AppColors.violetLight
                                            : AppColors.primaryLight,
                                      ),
                                      StatusBadge(
                                        label:
                                            user.active ? 'ACTIVE' : 'INACTIVE',
                                        color: user.active
                                            ? AppColors.sage
                                            : AppColors.sos,
                                        backgroundColor: user.active
                                            ? AppColors.sageLight
                                            : AppColors.sosLight,
                                      ),
                                      if (isSelf)
                                        const StatusBadge(
                                          label: 'You',
                                          color: AppColors.textSecondary,
                                          backgroundColor: AppColors.background,
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    user.email,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (val) {
                                if (val == 'edit') {
                                  _editMemberProfile(user);
                                } else if (val == 'status') {
                                  _toggleActive(user);
                                } else if (val == 'role') {
                                  _toggleRole(user);
                                } else if (val == 'delete') {
                                  _deleteUser(user);
                                }
                              },
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit Profile'),
                                ),
                                if (!isSelf) ...[
                                  PopupMenuItem(
                                    value: 'status',
                                    child: Text(
                                      user.active
                                          ? 'Deactivate Account'
                                          : 'Activate Account',
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'role',
                                    child: Text(
                                      user.isAdmin
                                          ? 'Change to User'
                                          : 'Promote to Admin',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text(
                                      'Delete Account',
                                      style: TextStyle(color: AppColors.sos),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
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
