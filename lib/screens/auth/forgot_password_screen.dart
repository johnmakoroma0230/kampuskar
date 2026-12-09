import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/validators.dart';
import '../../widgets/widgets.dart';

/// Screen 5 – Reset password with an SMS code (two steps).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialPhone});

  /// Phone number passed from the login screen, if already typed.
  final String? initialPhone;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phone;
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  bool _codeSent = false;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: widget.initialPhone ?? '');
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final state = AppScope.read(context);
    if (!_codeSent) {
      if (!state.phoneExists(_phone.text)) {
        showSnack(context, 'No KampusKar account uses this number');
        return;
      }
      setState(() => _codeSent = true);
      showSnack(context, 'Demo: a reset code was sent by SMS (use any 6 digits)');
      return;
    }
    state.resetPassword(_phone.text, _newPassword.text);
    Navigator.pop(context);
    showSnack(context, 'Password updated. Please log in.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _codeSent
                    ? 'Enter the 6-digit code we sent and choose a new password.'
                    : 'Enter the phone number linked to your account. We will send you a reset code by SMS.',
                style: const TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _phone,
                label: 'Phone number',
                icon: Icons.phone_android,
                keyboardType: TextInputType.phone,
                readOnly: _codeSent,
                validator: Validators.phone,
              ),
              if (_codeSent) ...[
                AppTextField(
                  controller: _code,
                  label: 'Reset code',
                  icon: Icons.sms_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  validator: Validators.otp,
                ),
                AppTextField(
                  controller: _newPassword,
                  label: 'New password',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  textInputAction: TextInputAction.done,
                  validator: Validators.password,
                ),
              ],
              const SizedBox(height: 8),
              PrimaryButton(
                label: _codeSent ? 'Update password' : 'Send reset code',
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
