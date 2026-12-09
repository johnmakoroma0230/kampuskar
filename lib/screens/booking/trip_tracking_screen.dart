import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 9 – Trip tracking: shows the trip stage, driver details and
/// lets the passenger cancel before the ride starts.
class TripTrackingScreen extends StatelessWidget {
  const TripTrackingScreen({super.key, required this.tripId});

  final String tripId;

  Future<void> _cancel(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Cancel this ride?',
      message: 'Your driver will be notified. Frequent cancellations may affect your account.',
      confirmLabel: 'Cancel ride',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    AppScope.read(context).cancelTrip(tripId);
    showSnack(context, 'Ride cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final trip = state.tripById(tripId);
    final status = trip.status;

    return Scaffold(
      appBar: AppBar(
        title: Text('Trip ${trip.id}'),
        leading: IconButton(
          tooltip: 'Back to home',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.popUntil(context, ModalRoute.withName(AppRoutes.shell)),
        ),
      ),
      body: FormPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MapPlaceholder(trip: trip),
            const SizedBox(height: 16),
            if (status == TripStatus.cancelled)
              const NoticeBanner(
                icon: Icons.cancel_outlined,
                color: AppColors.danger,
                message: 'This ride was cancelled. No fare is charged.',
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TripTimeline(status: status),
                ),
              ),
            if (trip.driver != null) ...[
              const SectionHeader(title: 'Your driver'),
              DriverInfoCard(driver: trip.driver!),
            ],
            const SectionHeader(title: 'Fare'),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    InfoRow(icon: Icons.payments_outlined, label: 'You pay', value: Fmt.money(trip.quote.perPassenger)),
                    InfoRow(icon: Icons.account_balance_wallet_outlined, label: 'Payment', value: trip.paymentMethod),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (status.isActive) ...[
              PrimaryButton(
                label: 'Simulate next stage (demo)',
                icon: Icons.fast_forward,
                variant: ButtonVariant.outlined,
                onPressed: () => state.advanceTrip(trip.id),
              ),
              const SizedBox(height: 10),
            ],
            if (status == TripStatus.requested || status == TripStatus.accepted)
              PrimaryButton(
                label: 'Cancel ride',
                variant: ButtonVariant.text,
                onPressed: () => _cancel(context),
              ),
            if (status == TripStatus.completed && trip.rating == null)
              PrimaryButton(
                label: 'Rate your trip',
                icon: Icons.star_rounded,
                onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.rateTrip, arguments: trip.id),
              ),
            if (status == TripStatus.inProgress) ...[
              const SizedBox(height: 10),
              PrimaryButton(
                label: 'Report a safety concern',
                icon: Icons.report_problem_outlined,
                variant: ButtonVariant.text,
                onPressed: () => Navigator.pushNamed(context, AppRoutes.reportProblem, arguments: trip.id),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Lightweight route preview. A real map loads only when needed to save data.
class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        gradient: LinearGradient(
          colors: [AppColors.primary.withValues(alpha: 0.15), AppColors.accent.withValues(alpha: 0.15)],
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('FROM', style: TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w700)),
                Text(trip.pickup, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                const Text('TO', style: TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w700)),
                Text(trip.destination, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(trip.vehicleType.icon, size: 48, color: AppColors.primary),
              Text(Fmt.km(trip.quote.distanceKm), style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ],
      ),
    );
  }
}
