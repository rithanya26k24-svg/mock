import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/admin_data_provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_layout.dart';

class ProfileEditScreen extends StatefulWidget {
  final UserProfile initialUser;
  final bool isAdminEditing;

  const ProfileEditScreen({
    super.key,
    required this.initialUser,
    this.isAdminEditing = false,
  });

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _bloodTypeCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _bioCtrl;
  late final TextEditingController _emNameCtrl;
  late final TextEditingController _emPhoneCtrl;
  late final TextEditingController _notesCtrl;
  late String _role;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.initialUser;
    _nameCtrl = TextEditingController(text: u.name);
    _emailCtrl = TextEditingController(text: u.email);
    _phoneCtrl = TextEditingController(text: u.phone);
    _ageCtrl = TextEditingController(text: u.age?.toString() ?? '');
    _bloodTypeCtrl = TextEditingController(text: u.bloodType);
    _addressCtrl = TextEditingController(text: u.address);
    _bioCtrl = TextEditingController(text: u.bio);
    _emNameCtrl = TextEditingController(text: u.emergencyContactName);
    _emPhoneCtrl = TextEditingController(text: u.emergencyContactPhone);
    _notesCtrl = TextEditingController(text: u.medicalNotes);
    _role = u.role;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _ageCtrl.dispose();
    _bloodTypeCtrl.dispose();
    _addressCtrl.dispose();
    _bioCtrl.dispose();
    _emNameCtrl.dispose();
    _emPhoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);

    final payload = <String, dynamic>{
      'name': _nameCtrl.text.trim(),
      'email': _emailCtrl.text.trim(),
      'phone': _phoneCtrl.text.trim(),
      'age': _ageCtrl.text.trim().isEmpty
          ? null
          : int.tryParse(_ageCtrl.text.trim()),
      'bloodType': _bloodTypeCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'bio': _bioCtrl.text.trim(),
      'emergencyContactName': _emNameCtrl.text.trim(),
      'emergencyContactPhone': _emPhoneCtrl.text.trim(),
      'medicalNotes': _notesCtrl.text.trim(),
      if (widget.isAdminEditing) 'role': _role,
    };

    String? error;
    if (widget.isAdminEditing) {
      error = await context
          .read<AdminDataProvider>()
          .updateMemberProfile(widget.initialUser.id, payload);
    } else {
      error = await context.read<AuthProvider>().updateProfile(payload);
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.sosDark,
          content: Text(error),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.sage,
        content: Text(
          widget.isAdminEditing
              ? 'Member profile saved to MongoDB.'
              : 'Your profile has been updated!',
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isEditingSelfAsAdmin =
        widget.isAdminEditing && widget.initialUser.id == auth.user?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdminEditing ? 'Edit Member' : 'Edit Profile'),
      ),
      body: ResponsiveScrollView(
        maxWidth: 560,
        padding: EdgeInsets.fromLTRB(
          ResponsiveBreakpoints.horizontalPadding(context),
          10,
          ResponsiveBreakpoints.horizontalPadding(context),
          36,
        ),
        children: [
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Basic Information',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _nameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Full Name',
                            prefixIcon: Icon(Icons.person_outline_rounded),
                          ),
                          validator: (v) {
                            if (v == null || v.trim().length < 2) {
                              return 'Enter at least 2 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.email_outlined),
                          ),
                          validator: (v) {
                            final value = v?.trim() ?? '';
                            if (value.isEmpty ||
                                !value.contains('@') ||
                                !value.contains('.')) {
                              return 'Enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            hintText: '+1-555-0101',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _addressCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Address',
                            prefixIcon: Icon(Icons.home_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _bioCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'About / Bio',
                            hintText: 'Share a short note about yourself',
                            prefixIcon: Icon(Icons.notes_rounded),
                          ),
                        ),
                        if (widget.isAdminEditing && !isEditingSelfAsAdmin) ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _role,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Account Role',
                              prefixIcon:
                                  Icon(Icons.admin_panel_settings_outlined),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'user',
                                child: Text('Member (User)'),
                              ),
                              DropdownMenuItem(
                                value: 'admin',
                                child: Text('Administrator'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _role = v);
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Health & Emergency Info',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _ageCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Age',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return null;
                                  }
                                  final n = int.tryParse(v.trim());
                                  if (n == null || n < 1 || n > 130) {
                                    return '1–130';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _bloodTypeCtrl,
                                textCapitalization:
                                    TextCapitalization.characters,
                                decoration: const InputDecoration(
                                  labelText: 'Blood Type',
                                  hintText: 'O+',
                                  prefixIcon: Icon(Icons.bloodtype_outlined),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emNameCtrl,
                          textCapitalization: TextCapitalization.words,
                          decoration: const InputDecoration(
                            labelText: 'Emergency Contact Name',
                            prefixIcon: Icon(Icons.emergency_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _emPhoneCtrl,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Emergency Contact Phone',
                            prefixIcon: Icon(Icons.phone_in_talk_outlined),
                          ),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _notesCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Medical Notes & Allergies',
                            prefixIcon:
                                Icon(Icons.medical_information_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.isAdminEditing
                        ? AppColors.violet
                        : AppColors.primary,
                  ),
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(_saving ? 'Saving...' : 'Save Changes'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
