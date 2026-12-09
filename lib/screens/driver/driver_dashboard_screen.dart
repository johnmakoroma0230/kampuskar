import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../services/fare_calculator.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 18 – Driver dashboard: approval status, go online, earnings and
/// the 5% commission owed (settled weekly by mobile money).
class DriverDashboardScreen extends StatefulWidget {
  const DriverDashboardScreen({super.key});

  @override
  State<DriverDashboardScreen> createState() => _DriverDashboardScreenState();
}

class _DriverDashboardScreenState extends State<DriverDashboardScreen> {
  bool _showRequest = true;

  // Demo incoming request shown when the driver is online.
  final _demoQuote = FareCalculator.quote(vehicleType: VehicleType.taxi, distanceKm: 6);

  Future<void> _logout() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will stop receiving ride requests.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (!ok || !mounted) return;
    AppScope.read(context).logout();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final driver = state.currentDriver;
    if (driver == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Driver')),
        body: EmptyState(
          icon: Icons.local_taxi,
          title: 'No driver profile',
          message: 'Submit a driver application to start driving with KampusKar.',
          actionLabel: 'Apply now',
          onAction: () => Navigator.pushNamed(context, AppRoutes.driverRegistration),
        ),
      );
    }

    final approved = driver.status == DriverStatus.approved;
    final trips = state.driverTrips;
    // Seed figures for the demo driver plus any trips completed in-app.
    final todayTrips = 6 + trips.length;
    final fares = 450.0 + trips.fold(0.0, (s, t) => s + t.quote.total);
    final commission = FareCalculator.round2(fares * FareCalculator.commissionRate);
    final isIndependent = driver.supplyModel == SupplyModel.independent;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver dashboard'),
        actions: [IconButton(tooltip: 'Log out', onPressed: _logout, icon: const Icon(Icons.logout))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primary,
                    child: Icon(driver.vehicleType.icon, color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(driver.fullName, style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          '${driver.vehicleType.label} · ${driver.plateNumber}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        Text(driver.supplyModel.label, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (!approved)
            NoticeBanner(
              icon: Icons.hourglass_top,
              color: AppColors.accent,
              message: 'Status: ${driver.status.label}. You will be able to go online after a coordinator approves your licence and vehicle.',
            ),
          Card(
            child: SwitchListTile(
              value: driver.isOnline,
              onChanged: approved ? state.toggleOnline : null,
              title: Text(driver.isOnline ? 'You are online' : 'You are offline'),
              subtitle: Text(approved ? 'Receive ride requests at campus pickup points' : 'Waiting for approval'),
              secondary: Icon(
                Icons.circle,
                color: driver.isOnline ? AppColors.primary : AppColors.muted,
                size: 16,
              ),
            ),
          ),
          if (approved && driver.isOnline && _showRequest) ...[
            const SectionHeader(title: 'New ride request'),
            Card(
              color: AppColors.accent.withValues(alpha: 0.1),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const InfoRow(icon: Icons.my_location, label: 'Pickup', value: 'Main Gate pickup point'),
                    const InfoRow(icon: Icons.place_outlined, label: 'Destination', value: 'Jui'),
                    InfoRow(icon: Icons.payments_outlined, label: 'Fare', value: Fmt.money(_demoQuote.total)),
                    if (isIndependent)
                      InfoRow(icon: Icons.account_balance_wallet_outlined, label: 'You keep (95%)', value: Fmt.money(_demoQuote.driverShare)),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: PrimaryButton(
                            label: 'Decline',
                            variant: ButtonVariant.outlined,
                            onPressed: () {
                              setState(() => _showRequest = false);
                              showSnack(context, 'Request declined');
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: PrimaryButton(
                            label: 'Accept',
                            onPressed: () {
                              setState(() => _showRequest = false);
                              showSnack(context, 'Accepted. Head to Main Gate pickup point.');
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SectionHeader(title: "Today's summary"),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.45,
            children: [
              StatTile(label: 'Trips completed', value: approved ? '$todayTrips' : '0', icon: Icons.route_outlined),
              StatTile(label: 'Fares collected', value: approved ? Fmt.money(fares) : Fmt.money(0), icon: Icons.payments_outlined),
              StatTile(
                label: 'Rating',
                value: driver.rating == 0 ? 'New' : driver.rating.toStringAsFixed(1),
                icon: Icons.star_rounded,
                color: AppColors.accent,
              ),
              StatTile(
                label: isIndependent ? 'Commission owed (5%)' : 'Paid by KampusKar',
                value: approved && isIndependent ? Fmt.money(commission) : '—',
                icon: Icons.account_balance_wallet_outlined,
                color: AppColors.info,
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (approved && isIndependent)
            PrimaryButton(
              label: 'Settle commission by mobile money',
              icon: Icons.phone_android,
              variant: ButtonVariant.outlined,
              onPressed: () => showSnack(
                context,
                'Weekly settlement via Orange Money / Afrimoney is planned for Phase 3.',
              ),
            ),
        ],
      ),
    );
  }
}
