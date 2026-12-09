import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../state/app_scope.dart';
import '../../widgets/widgets.dart';

enum _TripFilter { all, active, completed, cancelled }

/// Screen 11 – Trip history with filters.
class TripHistoryScreen extends StatefulWidget {
  const TripHistoryScreen({super.key});

  @override
  State<TripHistoryScreen> createState() => _TripHistoryScreenState();
}

class _TripHistoryScreenState extends State<TripHistoryScreen> {
  _TripFilter _filter = _TripFilter.all;

  bool _matches(Trip t) {
    switch (_filter) {
      case _TripFilter.all:
        return true;
      case _TripFilter.active:
        return t.status.isActive;
      case _TripFilter.completed:
        return t.status == TripStatus.completed;
      case _TripFilter.cancelled:
        return t.status == TripStatus.cancelled;
    }
  }

  String _label(_TripFilter f) => switch (f) {
        _TripFilter.all => 'All',
        _TripFilter.active => 'Active',
        _TripFilter.completed => 'Completed',
        _TripFilter.cancelled => 'Cancelled',
      };

  @override
  Widget build(BuildContext context) {
    final trips = AppScope.of(context).myTrips.where(_matches).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My trips'), automaticallyImplyLeading: false),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: _TripFilter.values
                  .map((f) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_label(f)),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: trips.isEmpty
                ? EmptyState(
                    icon: Icons.history_rounded,
                    title: 'No trips here yet',
                    message: 'Your ${_label(_filter).toLowerCase()} trips will appear here.',
                    actionLabel: 'Book a ride',
                    onAction: () => Navigator.pushNamed(context, AppRoutes.bookRide),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: trips.length,
                    itemBuilder: (context, i) => TripCard(
                      trip: trips[i],
                      onTap: () => Navigator.pushNamed(
                        context,
                        trips[i].status.isActive ? AppRoutes.tripTracking : AppRoutes.tripDetails,
                        arguments: trips[i].id,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
