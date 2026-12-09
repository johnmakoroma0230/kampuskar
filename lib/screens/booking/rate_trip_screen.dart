import 'package:flutter/material.dart';

import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 10 – Rate the driver after a completed trip.
class RateTripScreen extends StatefulWidget {
  const RateTripScreen({super.key, required this.tripId});

  final String tripId;

  @override
  State<RateTripScreen> createState() => _RateTripScreenState();
}

class _RateTripScreenState extends State<RateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _comment = TextEditingController();
  int _rating = 0;
  final Set<String> _tags = {};

  static const _positive = ['Safe driving', 'On time', 'Polite', 'Clean vehicle', 'Fair fare'];
  static const _negative = ['Late pickup', 'Unsafe driving', 'Overcharged', 'Rude', 'Dirty vehicle'];

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final text = [
      if (_tags.isNotEmpty) _tags.join(', '),
      if (_comment.text.trim().isNotEmpty) _comment.text.trim(),
    ].join(' – ');
    AppScope.read(context).rateTrip(widget.tripId, _rating, text.isEmpty ? null : text);
    Navigator.popUntil(context, ModalRoute.withName(AppRoutes.shell));
    showSnack(context, 'Thanks! Your feedback helps keep KampusKar safe.');
  }

  @override
  Widget build(BuildContext context) {
    final trip = AppScope.of(context).tripById(widget.tripId);
    final tags = _rating > 0 && _rating <= 3 ? _negative : _positive;

    return Scaffold(
      appBar: AppBar(title: const Text('Rate your trip')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 8),
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.accent.withValues(alpha: 0.2),
                child: Icon(trip.vehicleType.icon, size: 36, color: AppColors.ink),
              ),
              const SizedBox(height: 12),
              Text(
                'How was your ride with ${trip.driver?.fullName ?? 'your driver'}?',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                '${trip.pickup} → ${trip.destination} · ${Fmt.money(trip.quote.perPassenger)}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              FormField<int>(
                initialValue: _rating,
                validator: (_) => _rating == 0 ? 'Please choose a star rating' : null,
                builder: (field) => Column(
                  children: [
                    RatingBar(
                      rating: _rating,
                      size: 40,
                      onChanged: (v) {
                        setState(() {
                          _rating = v;
                          _tags.clear();
                        });
                        field.didChange(v);
                      },
                    ),
                    if (field.hasError)
                      Text(field.errorText!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: tags
                    .map((t) => FilterChip(
                          label: Text(t),
                          selected: _tags.contains(t),
                          onSelected: (on) => setState(() => on ? _tags.add(t) : _tags.remove(t)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 20),
              AppTextField(
                controller: _comment,
                label: _rating > 0 && _rating <= 2 ? 'What went wrong? (required)' : 'Comment (optional)',
                icon: Icons.chat_bubble_outline,
                maxLines: 4,
                maxLength: 300,
                textInputAction: TextInputAction.newline,
                keyboardType: TextInputType.multiline,
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (_rating > 0 && _rating <= 2 && text.length < 10) {
                    return 'Please describe the problem (at least 10 characters)';
                  }
                  return null;
                },
              ),
              PrimaryButton(label: 'Submit rating', onPressed: _submit),
              const SizedBox(height: 8),
              PrimaryButton(
                label: 'Skip for now',
                variant: ButtonVariant.text,
                onPressed: () => Navigator.popUntil(context, ModalRoute.withName(AppRoutes.shell)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
