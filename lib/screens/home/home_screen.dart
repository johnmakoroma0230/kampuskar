import 'package:flutter/material.dart';

import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../widgets/widgets.dart';
import 'main_shell.dart';

/// Screen 6 – Passenger home: book a ride, quick actions, next departures.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;
    final active = state.activeTrip;
    final upcoming = state.departures.where((d) => !d.isFull).take(3).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, ${user?.firstName ?? 'there'} 👋', style: Theme.of(context).textTheme.titleLarge),
                    Row(
                      children: [
                        const Icon(Icons.school_outlined, size: 16, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            user?.campus ?? '',
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Report a problem',
                onPressed: () => Navigator.pushNamed(context, AppRoutes.reportProblem),
                icon: const Icon(Icons.support_agent),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _BookCard(onTap: () => Navigator.pushNamed(context, AppRoutes.bookRide)),
          if (active != null) ...[
            const SizedBox(height: 16),
            Card(
              color: AppColors.accent.withValues(alpha: 0.12),
              child: ListTile(
                leading: const Icon(Icons.directions_car, color: AppColors.ink),
                title: Text('Active trip to ${active.destination}'),
                subtitle: Text(active.status.label),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.pushNamed(context, AppRoutes.tripTracking, arguments: active.id),
              ),
            ),
          ],
          const SectionHeader(title: 'Quick actions'),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.6,
            children: [
              _QuickAction(
                icon: Icons.groups,
                label: 'Shared departures',
                onTap: () => onSwitchTab(ShellTab.departures),
              ),
              _QuickAction(
                icon: Icons.history_rounded,
                label: 'My trips',
                onTap: () => onSwitchTab(ShellTab.trips),
              ),
              _QuickAction(
                icon: Icons.report_problem_outlined,
                label: 'Report a problem',
                onTap: () => Navigator.pushNamed(context, AppRoutes.reportProblem),
              ),
              _QuickAction(
                icon: Icons.local_taxi,
                label: 'Drive with us',
                onTap: () => Navigator.pushNamed(context, AppRoutes.driverRegistration),
              ),
            ],
          ),
          SectionHeader(
            title: 'Next board-and-go departures',
            actionLabel: 'See all',
            onAction: () => onSwitchTab(ShellTab.departures),
          ),
          if (upcoming.isEmpty)
            const Text('No open departures right now.')
          else
            ...upcoming.map(
              (d) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(d.vehicleType.icon, color: AppColors.primary),
                  title: Text('Campus → ${d.destination}'),
                  subtitle: Text('${d.slot.label} · ${d.seatsLeft} seats left'),
                  trailing: Text(d.slot.time, style: const TextStyle(fontWeight: FontWeight.w800)),
                  onTap: () => onSwitchTab(ShellTab.departures),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Where are you going?',
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'See your fare before you ride.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.search, color: AppColors.muted),
                    SizedBox(width: 10),
                    Expanded(child: Text('Choose destination', style: TextStyle(color: AppColors.muted))),
                    Icon(Icons.arrow_forward, color: AppColors.primary),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: AppColors.primary, size: 28),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
