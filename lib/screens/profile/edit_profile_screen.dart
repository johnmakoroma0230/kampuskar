import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../state/app_scope.dart';
import '../../utils/validators.dart';
import '../../widgets/widgets.dart';

/// Screen 16 – Edit profile and emergency contact. Returns `true` when saved.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _contactName;
  late final TextEditingController _contactPhone;
  String? _campus;
  bool _initialised = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    final user = AppScope.read(context).currentUser!;
    _name = TextEditingController(text: user.fullName);
    _email = TextEditingController(text: user.email ?? '');
    _contactName = TextEditingController(text: user.emergencyContactName ?? '');
    _contactPhone = TextEditingController(text: user.emergencyContactPhone ?? '');
    _campus = user.campus;
    _initialised = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _contactName.dispose();
    _contactPhone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final state = AppScope.read(context);
    final updated = state.currentUser!.copyWith(
      fullName: _name.text.trim(),
      email: _email.text.trim(),
      campus: _campus,
      emergencyContactName: _contactName.text.trim(),
      emergencyContactPhone: _contactPhone.text.trim().isEmpty
          ? ''
          : Validators.normalisePhone(_contactPhone.text),
    );
    state.updateProfile(updated);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit profile')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _name,
                label: 'Full name',
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
                validator: Validators.fullName,
              ),
              AppTextField(
                controller: _email,
                label: 'Email (optional)',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: Validators.optionalEmail,
              ),
              AppDropdownField<String>(
                label: 'Campus',
                icon: Icons.school_outlined,
                value: _campus,
                items: SampleData.activeCampuses.map((c) => c.name).toList(),
                itemLabel: (s) => s,
                onChanged: (v) => setState(() => _campus = v),
              ),
              const SectionHeader(title: 'Emergency contact'),
              const NoticeBanner(
                message: 'Shared only with campus coordinators if a safety report is raised on one of your trips.',
              ),
              AppTextField(
                controller: _contactName,
                label: 'Contact name',
                icon: Icons.person_outline,
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  final hasPhone = _contactPhone.text.trim().isNotEmpty;
                  if ((v ?? '').trim().isEmpty) {
                    return hasPhone ? 'Add a name for this contact' : null;
                  }
                  return Validators.fullName(v);
                },
              ),
              AppTextField(
                controller: _contactPhone,
                label: 'Contact phone',
                icon: Icons.phone_android,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.done,
                validator: (v) {
                  final hasName = _contactName.text.trim().isNotEmpty;
                  if ((v ?? '').trim().isEmpty) {
                    return hasName ? 'Add a phone number for this contact' : null;
                  }
                  return Validators.phone(v);
                },
              ),
              const SizedBox(height: 8),
              PrimaryButton(label: 'Save changes', onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }
}
