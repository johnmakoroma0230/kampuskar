import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 19 – Campus coordinator / admin dashboard with three tabs:
/// overview, driver approvals and complaints.
class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will leave the coordinator dashboard.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    AppScope.read(context).logout();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final pending = state.pendingDrivers.length;
    final openComplaints = state.complaints.where((c) => !c.resolved).length;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Coordinator dashboard'),
          actions: [
            IconButton(tooltip: 'Log out', onPressed: () => _logout(context), icon: const Icon(Icons.logout)),
          ],
          bottom: TabBar(
            tabs: [
              const Tab(text: 'Overview'),
              Tab(text: 'Drivers ($pending)'),
              Tab(text: 'Reports ($openComplaints)'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_OverviewTab(), _DriversTab(), _ComplaintsTab()],
        ),
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final trips = state.allTrips;
    final completed = trips.where((t) => t.status == TripStatus.completed).length;
    final cancelled = trips.where((t) => t.status == TripStatus.cancelled).length;
    final approved = state.drivers.where((d) => d.status == DriverStatus.approved).length;
    final online = state.drivers.where((d) => d.isOnline).length;
    final completionRate = trips.isEmpty ? 0 : (completed / trips.length * 100).round();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const NoticeBanner(message: 'Limkokwing pilot · KPIs used to decide when to add a new campus.'),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            StatTile(label: 'Trips recorded', value: '${trips.length}', icon: Icons.route_outlined),
            StatTile(label: 'Completion rate', value: '$completionRate%', icon: Icons.check_circle_outline),
            StatTile(label: 'Approved drivers', value: '$approved', icon: Icons.verified_user_outlined, color: AppColors.info),
            StatTile(label: 'Drivers online', value: '$online', icon: Icons.circle, color: AppColors.accent),
            StatTile(label: 'Cancelled trips', value: '$cancelled', icon: Icons.cancel_outlined, color: AppColors.danger),
            StatTile(
              label: 'Commission (5%)',
              value: Fmt.money(state.totalCommission),
              icon: Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
        const SectionHeader(title: 'Vehicle-supply models'),
        Card(
          child: Column(
            children: SupplyModel.values.map((m) {
              final count = state.drivers.where((d) => d.supplyModel == m).length;
              return ListTile(
                title: Text(m.label),
                subtitle: Text(m.description),
                trailing: Text('$count', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _DriversTab extends StatelessWidget {
  const _DriversTab();

  Future<void> _decide(BuildContext context, Driver d, DriverStatus status) async {
    final approve = status == DriverStatus.approved;
    final ok = await showConfirmDialog(
      context,
      title: approve ? 'Approve ${d.fullName}?' : 'Suspend ${d.fullName}?',
      message: approve
          ? 'Confirm the licence ${d.licenceNumber} (expires ${Fmt.date(d.licenceExpiry)}) and vehicle ${d.plateNumber} have been checked.'
          : 'The driver will not receive bookings until reinstated.',
      confirmLabel: approve ? 'Approve' : 'Suspend',
      destructive: !approve,
    );
    if (!ok || !context.mounted) return;
    AppScope.read(context).setDriverStatus(d.id, status);
    showSnack(context, '${d.fullName} ${approve ? 'approved' : 'suspended'}');
  }

  @override
  Widget build(BuildContext context) {
    final drivers = AppScope.of(context).drivers.toList()
      // Pending applications first, then approved, then suspended.
      ..sort((a, b) {
        final byStatus = a.status.index.compareTo(b.status.index);
        return byStatus != 0 ? byStatus : a.fullName.compareTo(b.fullName);
      });

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: drivers.length,
      itemBuilder: (context, i) {
        final d = drivers[i];
        final pending = d.status == DriverStatus.pending;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(d.vehicleType.icon, color: AppColors.primary),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(d.fullName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      ),
                      Text(
                        d.status.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: pending
                              ? AppColors.accent
                              : d.status == DriverStatus.approved
                                  ? AppColors.primary
                                  : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${d.vehicleType.label} · ${d.plateNumber} · ${d.vehicleColour}\n'
                    'Licence ${d.licenceNumber} · ${d.supplyModel.label}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (d.status != DriverStatus.suspended)
                        TextButton(
                          onPressed: () => _decide(context, d, DriverStatus.suspended),
                          child: Text(pending ? 'Reject' : 'Suspend'),
                        ),
                      if (d.status != DriverStatus.approved)
                        FilledButton(
                          style: FilledButton.styleFrom(minimumSize: const Size(100, 40)),
                          onPressed: () => _decide(context, d, DriverStatus.approved),
                          child: Text(pending ? 'Approve' : 'Reinstate'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ComplaintsTab extends StatelessWidget {
  const _ComplaintsTab();

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final complaints = state.complaints;
    if (complaints.isEmpty) {
      return const EmptyState(
        icon: Icons.inbox_outlined,
        title: 'No reports',
        message: 'Passenger complaints and safety reports will appear here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: complaints.length,
      itemBuilder: (context, i) {
        final c = complaints[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (c.urgent) const Icon(Icons.priority_high, color: AppColors.danger, size: 20),
                      Expanded(
                        child: Text(
                          '${c.category} · ${c.id}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        c.resolved ? 'Resolved' : 'Open',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: c.resolved ? AppColors.primary : AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${c.reporterName} · ${Fmt.dateTime(c.createdAt)}${c.tripId != null ? ' · Trip ${c.tripId}' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Text(c.description),
                  if (!c.resolved)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () {
                          state.resolveComplaint(c.id);
                          showSnack(context, '${c.id} marked as resolved');
                        },
                        icon: const Icon(Icons.check),
                        label: const Text('Mark resolved'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
