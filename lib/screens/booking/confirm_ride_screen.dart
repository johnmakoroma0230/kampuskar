import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 8 – Confirm ride: review the booking passed from Book Ride,
/// pick a payment method and send the request.
class ConfirmRideScreen extends StatefulWidget {
  const ConfirmRideScreen({super.key, required this.request});

  final BookingRequest request;

  @override
  State<ConfirmRideScreen> createState() => _ConfirmRideScreenState();
}

class _ConfirmRideScreenState extends State<ConfirmRideScreen> {
  String _payment = SampleData.paymentMethods.first;
  bool _loading = false;

  Future<void> _confirm() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final trip = AppScope.read(context).requestTrip(widget.request, _payment);
    // Replace this screen so "Back" from tracking returns to Book Ride/Home.
    Navigator.pushReplacementNamed(context, AppRoutes.tripTracking, arguments: trip.id);
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.request;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm your ride')),
      body: FormPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    InfoRow(icon: Icons.my_location, label: 'Pickup', value: r.pickup),
                    InfoRow(icon: Icons.place_outlined, label: 'Destination', value: r.destination),
                    InfoRow(icon: Icons.route_outlined, label: 'Distance', value: Fmt.km(r.quote.distanceKm)),
                    InfoRow(icon: r.quote.vehicleType.icon, label: 'Vehicle', value: r.quote.vehicleType.label),
                    InfoRow(icon: Icons.groups, label: 'Ride type', value: r.quote.mode.label),
                    if (r.note != null) InfoRow(icon: Icons.chat_bubble_outline, label: 'Note', value: r.note!),
                  ],
                ),
              ),
            ),
            const SectionHeader(title: 'Fare'),
            FareBreakdownCard(quote: r.quote),
            const SectionHeader(title: 'Payment method'),
            Card(
              child: Column(
                children: SampleData.paymentMethods.map((m) {
                  final enabled = SampleData.enabledPaymentMethods.contains(m);
                  return ListTile(
                    enabled: enabled,
                    leading: Icon(
                      _payment == m ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                      color: enabled ? AppColors.primary : null,
                    ),
                    title: Text(m),
                    subtitle: enabled ? null : const Text('Coming in Phase 3'),
                    onTap: enabled ? () => setState(() => _payment = m) : null,
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            const NoticeBanner(
              icon: Icons.sms_outlined,
              message: 'You will receive an SMS with your driver\'s name and vehicle number in case mobile data drops.',
            ),
            PrimaryButton(
              label: 'Request ${r.quote.vehicleType.label.toLowerCase()} · ${Fmt.money(r.quote.perPassenger)}',
              isLoading: _loading,
              onPressed: _confirm,
            ),
            const SizedBox(height: 8),
            PrimaryButton(
              label: 'Edit booking',
              variant: ButtonVariant.text,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
