import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/widgets.dart';

/// Screen 4 – Create account (passenger or driver).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _universityId = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  String? _campus = SampleData.activeCampuses.first.name;
  UserRole _role = UserRole.passenger;
  bool _acceptedTerms = false;
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _universityId, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final state = AppScope.read(context);
    final error = state.register(
      fullName: _name.text,
      phone: _phone.text,
      password: _password.text,
      campus: _campus!,
      universityId: _universityId.text,
      // Drivers start as passengers until their driver application is submitted.
      role: UserRole.passenger,
      email: _email.text,
    );
    setState(() => _loading = false);
    if (error != null) {
      showSnack(context, error);
      return;
    }
    if (_role == UserRole.driver) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.driverRegistration, (r) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.shell, (r) => false);
      showSnack(context, 'Welcome to KampusKar, ${state.currentUser!.firstName}!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('I want to', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SegmentedButton<UserRole>(
                segments: const [
                  ButtonSegment(value: UserRole.passenger, label: Text('Ride'), icon: Icon(Icons.person_outline)),
                  ButtonSegment(value: UserRole.driver, label: Text('Drive'), icon: Icon(Icons.local_taxi)),
                ],
                selected: {_role},
                onSelectionChanged: (s) => setState(() => _role = s.first),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _name,
                label: 'Full name',
                hint: 'e.g. Zainab Jalloh',
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
                validator: Validators.fullName,
              ),
              AppTextField(
                controller: _phone,
                label: 'Phone number',
                hint: '076 123 456',
                icon: Icons.phone_android,
                keyboardType: TextInputType.phone,
                helperText: 'Used for login and SMS ride confirmations',
                validator: (v) {
                  final err = Validators.phone(v);
                  if (err != null) return err;
                  if (AppScope.read(context).phoneExists(v!)) return 'This number is already registered';
                  return null;
                },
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
                items: SampleData.campuses.map((c) => c.name).toList(),
                itemLabel: (name) {
                  final c = SampleData.campuses.firstWhere((x) => x.name == name);
                  return c.active ? name : '$name (coming soon)';
                },
                isItemEnabled: (name) => SampleData.campuses.firstWhere((x) => x.name == name).active,
                onChanged: (v) => setState(() => _campus = v),
              ),
              AppTextField(
                controller: _universityId,
                label: 'Student / staff ID',
                hint: '9 digits, e.g. 905006306',
                icon: Icons.school_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
                validator: Validators.universityId,
              ),
              AppTextField(
                controller: _password,
                label: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
                helperText: 'At least 8 characters with a letter and a number',
                validator: Validators.password,
              ),
              AppTextField(
                controller: _confirm,
                label: 'Confirm password',
                icon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: Validators.confirmPassword(() => _password.text),
              ),
              FormField<bool>(
                initialValue: _acceptedTerms,
                validator: (v) => v == true ? null : 'You must accept the terms to continue',
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _acceptedTerms,
                      onChanged: (v) {
                        setState(() => _acceptedTerms = v ?? false);
                        field.didChange(v);
                      },
                      title: const Text('I agree to the KampusKar terms, safety rules and privacy notice'),
                    ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(
                          field.errorText!,
                          style: const TextStyle(color: AppColors.danger, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: _role == UserRole.driver ? 'Continue to driver details' : 'Create account',
                isLoading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Already have an account? Log in'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
