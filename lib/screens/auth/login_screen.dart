import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/widgets.dart';

/// Screen 3 – Login with phone number and password.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 700)); // simulated network
    if (!mounted) return;

    final state = AppScope.read(context);
    final error = state.login(_phone.text, _password.text);
    setState(() => _loading = false);
    if (error != null) {
      showSnack(context, error);
      return;
    }
    goToHomeForRole(context, state.currentUser!.role);
  }

  void _fillDemo(String phone, String password) {
    _phone.text = phone;
    _password.text = password;
    _formKey.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              const Align(alignment: Alignment.centerLeft, child: KampusKarLogo(size: 44)),
              const SizedBox(height: 32),
              Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 6),
              const Text('Log in to book your campus ride.', style: TextStyle(color: AppColors.muted)),
              const SizedBox(height: 28),
              AppTextField(
                controller: _phone,
                label: 'Phone number',
                hint: '076 123 456',
                icon: Icons.phone_android,
                keyboardType: TextInputType.phone,
                validator: Validators.phone,
              ),
              AppTextField(
                controller: _password,
                label: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (v) => Validators.notEmpty(v, field: 'Password'),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pushNamed(
                    context,
                    AppRoutes.forgotPassword,
                    arguments: _phone.text,
                  ),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(label: 'Log in', isLoading: _loading, onPressed: _submit),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('New to KampusKar?'),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
                    child: const Text('Create account'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _DemoAccounts(onPick: _fillDemo),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sends the user to the correct home screen for their role and clears
/// the back stack so "Back" does not return to the login screen.
void goToHomeForRole(BuildContext context, UserRole role) {
  final route = switch (role) {
    UserRole.passenger => AppRoutes.shell,
    UserRole.driver => AppRoutes.driverDashboard,
    UserRole.admin => AppRoutes.adminDashboard,
  };
  Navigator.pushNamedAndRemoveUntil(context, route, (r) => false);
}

class _DemoAccounts extends StatelessWidget {
  const _DemoAccounts({required this.onPick});

  final void Function(String phone, String password) onPick;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Demo accounts (tap to fill)', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.person_outline, size: 18),
                  label: const Text('Passenger'),
                  onPressed: () => onPick('076123456', 'kampus123'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.local_taxi, size: 18),
                  label: const Text('Driver'),
                  onPressed: () => onPick('077000111', 'driver123'),
                ),
                ActionChip(
                  avatar: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                  label: const Text('Admin'),
                  onPressed: () => onPick('088000999', 'admin123'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
