import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/responsive_layout.dart';
import 'profile_edit_screen.dart';

class ProfileViewScreen extends StatelessWidget {
  final UserProfile? overrideUser;
  final bool isAdminEditing;

  const ProfileViewScreen({
    super.key,
    this.overrideUser,
    this.isAdminEditing = false,
  });

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = overrideUser ?? auth.user;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Profile')),
        body: const Center(child: Text('No profile available.')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(isAdminEditing ? 'Member Profile' : 'My Profile'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileEditScreen(
                    initialUser: user,
                    isAdminEditing: isAdminEditing,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.edit_rounded, size: 20),
            label: const Text('Edit'),
          ),
        ],
      ),
      body: ResponsiveScrollView(
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          8,
          ResponsiveBreakpoints.horizontalPadding(context),
          36,
        ),
        children: [
          // Header Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: user.isAdmin
                        ? AppColors.violetLight
                        : AppColors.primaryLight,
                    child: Text(
                      user.firstName.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: user.isAdmin
                            ? AppColors.violet
                            : AppColors.primaryDark,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.name,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    user.email,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  StatusBadge(
                    label: user.isAdmin ? 'ADMINISTRATOR' : 'MEMBER',
                    color: user.isAdmin
                        ? AppColors.violet
                        : AppColors.primaryDark,
                    backgroundColor: user.isAdmin
                        ? AppColors.violetLight
                        : AppColors.primaryLight,
                    icon: user.isAdmin
                        ? Icons.admin_panel_settings_rounded
                        : Icons.person_rounded,
                  ),
                  if (user.bio.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Text(
                      user.bio,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          Text('Contact Information',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.email_outlined,
                  label: 'Email Address',
                  value: user.email,
                ),
                const Divider(height: 1),
                _ProfileInfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone Number',
                  value: user.phone.isNotEmpty ? user.phone : 'Not added yet',
                ),
                const Divider(height: 1),
                _ProfileInfoRow(
                  icon: Icons.home_outlined,
                  label: 'Address',
                  value:
                      user.address.isNotEmpty ? user.address : 'Not added yet',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          Text('Health & Personal Details',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                _ProfileInfoRow(
                  icon: Icons.cake_outlined,
                  label: 'Age',
                  value: user.age != null ? '${user.age} years' : 'Not specified',
                ),
                const Divider(height: 1),
                _ProfileInfoRow(
                  icon: Icons.bloodtype_outlined,
                  label: 'Blood Type',
                  value: user.bloodType.isNotEmpty
                      ? user.bloodType
                      : 'Not specified',
                ),
                const Divider(height: 1),
                _ProfileInfoRow(
                  icon: Icons.emergency_outlined,
                  label: 'Emergency Contact',
                  value: user.emergencyContactName.isNotEmpty
                      ? '${user.emergencyContactName}${user.emergencyContactPhone.isNotEmpty ? ' • ${user.emergencyContactPhone}' : ''}'
                      : 'Not added yet',
                ),
                const Divider(height: 1),
                _ProfileInfoRow(
                  icon: Icons.medical_information_outlined,
                  label: 'Medical Notes',
                  value: user.medicalNotes.isNotEmpty
                      ? user.medicalNotes
                      : 'No notes added',
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isAdminEditing ? AppColors.violet : AppColors.primary,
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ProfileEditScreen(
                    initialUser: user,
                    isAdminEditing: isAdminEditing,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.edit_rounded),
            label: Text(
              isAdminEditing ? 'Edit Member Profile' : 'Edit My Profile',
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      leading: Icon(icon, color: AppColors.primaryDark, size: 24),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.textMuted,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          value,
          style: const TextStyle(
            fontSize: 16.5,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
