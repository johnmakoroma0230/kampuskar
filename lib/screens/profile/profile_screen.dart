import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';
import '../home/main_shell.dart';

/// Screen 15 – Profile and account menu.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onSwitchTab});

  final ValueChanged<int> onSwitchTab;

  Future<void> _logout(BuildContext context) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You will need your phone number and password to log in again.',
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
    final user = state.currentUser;
    if (user == null) return const SizedBox.shrink();
    final completed = state.myTrips.where((t) => t.status == TripStatus.completed).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      user.initials,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.fullName, style: Theme.of(context).textTheme.titleLarge),
                        Text(Fmt.phone(user.phone), style: Theme.of(context).textTheme.bodySmall),
                        Text('${user.role.label} · ${user.campus}', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: StatTile(label: 'Completed trips', value: '$completed', icon: Icons.check_circle_outline)),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Seats reserved',
                  value: '${state.departures.where((d) => d.reservedByMe).length}',
                  icon: Icons.event_seat_outlined,
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SectionHeader(title: 'Account'),
          Card(
            child: Column(
              children: [
                _MenuTile(
                  icon: Icons.edit_outlined,
                  title: 'Edit profile',
                  onTap: () async {
                    final saved = await Navigator.pushNamed(context, AppRoutes.editProfile);
                    if (saved == true && context.mounted) showSnack(context, 'Profile updated');
                  },
                ),
                _MenuTile(icon: Icons.history_rounded, title: 'Trip history', onTap: () => onSwitchTab(ShellTab.trips)),
                _MenuTile(
                  icon: Icons.local_taxi,
                  title: 'Become a KampusKar driver',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.driverRegistration),
                ),
                _MenuTile(
                  icon: Icons.support_agent,
                  title: 'Report a problem',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.reportProblem),
                ),
                _MenuTile(
                  icon: Icons.info_outline,
                  title: 'About KampusKar',
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: 'KampusKar',
                    applicationVersion: '1.0.0 (Limkokwing pilot)',
                    applicationIcon: const KampusKarLogo(size: 32),
                    children: const [
                      Text('A campus ride-hailing and transport management prototype for Sierra Leone, '
                          'built with Flutter by BSEM Group 8, Limkokwing University.'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: 'Log out',
            icon: Icons.logout,
            variant: ButtonVariant.outlined,
            onPressed: () => _logout(context),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.icon, required this.title, required this.onTap});

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
