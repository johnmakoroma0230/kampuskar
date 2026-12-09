import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/widgets.dart';

/// Screen 17 – Driver application: licence, vehicle and supply model.
/// A driver cannot receive bookings until an administrator approves them.
class DriverRegistrationScreen extends StatefulWidget {
  const DriverRegistrationScreen({super.key});

  @override
  State<DriverRegistrationScreen> createState() => _DriverRegistrationScreenState();
}

class _DriverRegistrationScreenState extends State<DriverRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _licence = TextEditingController();
  final _expiry = TextEditingController();
  final _plate = TextEditingController();
  final _colour = TextEditingController();

  DateTime? _expiryDate;
  VehicleType? _vehicle;
  SupplyModel? _model;
  bool _consent = false;
  bool _loading = false;

  @override
  void dispose() {
    _licence.dispose();
    _expiry.dispose();
    _plate.dispose();
    _colour.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 365)),
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      helpText: 'Licence expiry date',
    );
    if (picked == null) return;
    setState(() {
      _expiryDate = picked;
      _expiry.text = Fmt.date(picked);
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final driver = AppScope.read(context).registerDriver(
      licenceNumber: _licence.text,
      licenceExpiry: _expiryDate!,
      vehicleType: _vehicle!,
      plateNumber: _plate.text,
      vehicleColour: _colour.text,
      supplyModel: _model!,
    );
    setState(() => _loading = false);
    await showSuccessDialog(
      context,
      title: 'Application submitted',
      message: 'Reference ${driver.id}. A campus coordinator will check your licence and vehicle. '
          'You can go online once you are approved.',
    );
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.driverDashboard, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = AppScope.of(context).currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Driver application')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NoticeBanner(
                icon: Icons.verified_user_outlined,
                message: 'Applying as ${user?.fullName ?? 'a new driver'}. '
                    'Your licence, vehicle registration and insurance will be checked before approval.',
              ),
              const SectionHeader(title: 'Driving licence'),
              AppTextField(
                controller: _licence,
                label: 'Licence number',
                hint: 'e.g. SL-DL-48213',
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.characters,
                validator: Validators.licenceNumber,
              ),
              AppTextField(
                controller: _expiry,
                label: 'Licence expiry date',
                icon: Icons.event_outlined,
                readOnly: true,
                onTap: _pickExpiry,
                validator: (_) {
                  if (_expiryDate == null) return 'Select the expiry date';
                  if (_expiryDate!.isBefore(DateTime.now())) return 'This licence has expired';
                  return null;
                },
              ),
              const SectionHeader(title: 'Vehicle'),
              AppDropdownField<VehicleType>(
                label: 'Vehicle type',
                icon: Icons.directions_car,
                value: _vehicle,
                items: VehicleType.values,
                itemLabel: (v) => '${v.label} (${v.seats} passenger seats)',
                onChanged: (v) => setState(() => _vehicle = v),
              ),
              AppTextField(
                controller: _plate,
                label: 'Registration / plate number',
                hint: 'e.g. AKD 214',
                icon: Icons.pin_outlined,
                textCapitalization: TextCapitalization.characters,
                validator: Validators.plateNumber,
              ),
              AppTextField(
                controller: _colour,
                label: 'Vehicle colour',
                icon: Icons.palette_outlined,
                textCapitalization: TextCapitalization.words,
                validator: (v) => Validators.minLength(v, 3, field: 'Vehicle colour'),
              ),
              const SectionHeader(title: 'How will you work with KampusKar?'),
              AppDropdownField<SupplyModel>(
                label: 'Partnership model',
                icon: Icons.handshake_outlined,
                value: _model,
                items: SupplyModel.values,
                itemLabel: (m) => m.label,
                onChanged: (m) => setState(() => _model = m),
              ),
              if (_model != null)
                NoticeBanner(icon: Icons.payments_outlined, color: AppColors.primary, message: _model!.description),
              FormField<bool>(
                initialValue: _consent,
                validator: (_) => _consent ? null : 'Consent is required for driver checks',
                builder: (field) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _consent,
                      onChanged: (v) {
                        setState(() => _consent = v ?? false);
                        field.didChange(v);
                      },
                      title: const Text(
                        'I confirm these details are true and consent to licence, vehicle and background checks.',
                      ),
                    ),
                    if (field.hasError)
                      Padding(
                        padding: const EdgeInsets.only(left: 12),
                        child: Text(field.errorText!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Submit application', isLoading: _loading, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
