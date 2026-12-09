import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 12 – Trip details: the recorded trip, fare, driver and rating.
class TripDetailsScreen extends StatelessWidget {
  const TripDetailsScreen({super.key, required this.tripId});

  final String tripId;

  @override
  Widget build(BuildContext context) {
    final trip = AppScope.of(context).tripById(tripId);

    return Scaffold(
      appBar: AppBar(title: Text('Trip ${trip.id}')),
      body: FormPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: StatusChip(status: trip.status)),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    InfoRow(icon: Icons.calendar_today_outlined, label: 'Date', value: Fmt.dateTime(trip.createdAt)),
                    InfoRow(icon: Icons.my_location, label: 'Pickup', value: trip.pickup),
                    InfoRow(icon: Icons.place_outlined, label: 'Destination', value: trip.destination),
                    InfoRow(icon: trip.vehicleType.icon, label: 'Vehicle', value: trip.vehicleType.label),
                    InfoRow(icon: Icons.groups, label: 'Ride type', value: trip.mode.label),
                    InfoRow(icon: Icons.account_balance_wallet_outlined, label: 'Payment', value: trip.paymentMethod),
                  ],
                ),
              ),
            ),
            const SectionHeader(title: 'Fare breakdown'),
            FareBreakdownCard(quote: trip.quote),
            if (trip.driver != null) ...[
              const SectionHeader(title: 'Driver'),
              DriverInfoCard(driver: trip.driver!),
            ],
            if (trip.status == TripStatus.completed) ...[
              const SectionHeader(title: 'Your rating'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: trip.rating == null
                      ? Row(
                          children: [
                            const Expanded(child: Text('You have not rated this trip.')),
                            TextButton(
                              onPressed: () => Navigator.pushNamed(context, AppRoutes.rateTrip, arguments: trip.id),
                              child: const Text('Rate now'),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            RatingBar(rating: trip.rating!, size: 24),
                            if (trip.feedback != null) ...[
                              const SizedBox(height: 6),
                              Text(trip.feedback!),
                            ],
                          ],
                        ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Book this trip again',
              icon: Icons.replay,
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.bookRide,
                arguments: BookingPrefill(destination: trip.destination, vehicleType: trip.vehicleType),
              ),
            ),
            const SizedBox(height: 10),
            PrimaryButton(
              label: 'Report a problem with this trip',
              icon: Icons.report_problem_outlined,
              variant: ButtonVariant.outlined,
              onPressed: () => Navigator.pushNamed(context, AppRoutes.reportProblem, arguments: trip.id),
            ),
          ],
        ),
      ),
    );
  }
}
