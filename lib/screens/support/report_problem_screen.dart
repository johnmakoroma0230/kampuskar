import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';

/// Screen 14 – Report a problem or complaint (optionally linked to a trip).
class ReportProblemScreen extends StatefulWidget {
  const ReportProblemScreen({super.key, this.tripId});

  /// Pre-selected trip when opened from Trip Details or Tracking.
  final String? tripId;

  @override
  State<ReportProblemScreen> createState() => _ReportProblemScreenState();
}

class _ReportProblemScreenState extends State<ReportProblemScreen> {
  static const _noTrip = 'Not about a specific trip';

  final _formKey = GlobalKey<FormState>();
  final _description = TextEditingController();
  late String? _trip = widget.tripId;
  String? _category;
  bool _urgent = false;
  bool _loading = false;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    final complaint = AppScope.read(context).submitComplaint(
      category: _category!,
      description: _description.text,
      tripId: _trip == _noTrip ? null : _trip,
      urgent: _urgent,
    );
    setState(() => _loading = false);
    await showSuccessDialog(
      context,
      title: 'Report received',
      message: 'Reference ${complaint.id}. A campus coordinator will review it'
          '${_urgent ? ' as a priority' : ' within 24 hours'}.',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final trips = AppScope.of(context).myTrips;
    final tripOptions = [_noTrip, ...trips.map((t) => t.id)];
    String tripLabel(String id) {
      if (id == _noTrip) return id;
      final t = trips.firstWhere((x) => x.id == id);
      return '${t.id} · to ${t.destination}';
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Report a problem')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Tell us what happened. Every trip is recorded, so we can follow up fare disputes, lost items and safety issues.',
                style: TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 20),
              AppDropdownField<String>(
                label: 'Related trip',
                icon: Icons.route_outlined,
                value: tripOptions.contains(_trip) ? _trip : null,
                items: tripOptions,
                itemLabel: tripLabel,
                onChanged: (v) => setState(() => _trip = v),
              ),
              AppDropdownField<String>(
                label: 'Category',
                icon: Icons.category_outlined,
                value: _category,
                items: SampleData.complaintCategories,
                itemLabel: (s) => s,
                onChanged: (v) => setState(() {
                  _category = v;
                  if (v == 'Safety concern') _urgent = true;
                }),
              ),
              AppTextField(
                controller: _description,
                label: 'Describe the problem',
                hint: 'What happened, when and where?',
                maxLines: 5,
                maxLength: 500,
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (text.isEmpty) return 'Please describe the problem';
                  if (text.length < 20) return 'Add a little more detail (at least 20 characters)';
                  return null;
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _urgent,
                onChanged: (v) => setState(() => _urgent = v),
                title: const Text('Mark as urgent'),
                subtitle: const Text('For safety issues that need immediate attention'),
              ),
              if (_urgent)
                const NoticeBanner(
                  icon: Icons.warning_amber_rounded,
                  color: AppColors.danger,
                  message: 'If you are in immediate danger, contact the police or campus security first.',
                ),
              const SizedBox(height: 8),
              PrimaryButton(label: 'Submit report', isLoading: _loading, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
