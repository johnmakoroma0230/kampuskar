import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_scope.dart';
import '../../utils/formatters.dart';
import '../../widgets/widgets.dart';

/// Screen 13 – Scheduled shared "board and go" departures after classes.
class DeparturesScreen extends StatelessWidget {
  const DeparturesScreen({super.key});

  Future<void> _reserve(BuildContext context, Departure d) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Reserve a seat to ${d.destination}?',
      message: 'Departs ${d.slot.time} from the campus pickup point. '
          'Your share is ${Fmt.money(d.farePerSeat)}, paid to the driver when you board.',
      confirmLabel: 'Reserve',
    );
    if (!ok || !context.mounted) return;
    final error = AppScope.read(context).reserveSeat(d.id);
    showSnack(context, error ?? 'Seat reserved. Be at the pickup point 5 minutes early.');
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final departures = state.departures;

    return Scaffold(
      appBar: AppBar(title: const Text('Board & go departures'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          const NoticeBanner(
            icon: Icons.groups,
            message: 'Shared vehicles leave from the designated campus pickup points after classes. '
                'The fare is split equally and the vehicle departs only when boarding and safety checks are complete.',
          ),
          for (final slot in DepartureSlot.values) ...[
            SectionHeader(title: '${slot.label} · ${slot.time}'),
            ...departures.where((d) => d.slot == slot).map(
                  (d) => DepartureCard(
                    departure: d,
                    onReserve: () => _reserve(context, d),
                    onCancel: () {
                      state.cancelSeat(d.id);
                      showSnack(context, 'Seat released');
                    },
                  ),
                ),
          ],
        ],
      ),
    );
  }
}
