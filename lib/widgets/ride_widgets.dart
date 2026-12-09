import 'package:flutter/material.dart';

import '../models/models.dart';
import '../services/fare_calculator.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// Coloured chip that shows a trip's status.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final TripStatus status;

  Color get _color {
    switch (status) {
      case TripStatus.requested:
        return AppColors.info;
      case TripStatus.accepted:
      case TripStatus.inProgress:
        return AppColors.accent;
      case TripStatus.completed:
        return AppColors.primary;
      case TripStatus.cancelled:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(color: _color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}

/// Selectable card for kekeh / taxi / private car with live price.
class VehicleOptionCard extends StatelessWidget {
  const VehicleOptionCard({
    super.key,
    required this.type,
    required this.selected,
    required this.price,
    required this.onTap,
  });

  final VehicleType type;
  final bool selected;
  final double price;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? AppColors.primary.withValues(alpha: 0.08) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          side: BorderSide(
            color: selected ? AppColors.primary : const Color(0xFFE6EAE8),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(type.icon, size: 32, color: selected ? AppColors.primary : AppColors.muted),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(type.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      Text(
                        'SLE ${type.baseFare.toStringAsFixed(0)} + ${type.perKm.toStringAsFixed(0)}/km · up to ${type.seats} seats',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(Fmt.money(price), style: const TextStyle(fontWeight: FontWeight.w800)),
                if (selected) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.check_circle, color: AppColors.primary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows how a fare is calculated, including shared split and commission.
class FareBreakdownCard extends StatelessWidget {
  const FareBreakdownCard({super.key, required this.quote, this.showCommission = false});

  final FareQuote quote;
  final bool showCommission;

  @override
  Widget build(BuildContext context) {
    final shared = quote.mode == RideMode.shared;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _line('Base fare (${quote.vehicleType.label})', Fmt.money(quote.baseFare)),
            _line(
              'Distance ${Fmt.km(quote.distanceKm)} × SLE ${quote.vehicleType.perKm.toStringAsFixed(0)}',
              Fmt.money(quote.distanceCharge),
            ),
            const Divider(height: 20),
            _line('Trip fare', Fmt.money(quote.total), bold: true),
            if (shared) ...[
              _line('Shared by', '${quote.passengers} passengers'),
              _line('Your share', Fmt.money(quote.perPassenger), bold: true, highlight: true),
            ],
            if (showCommission) ...[
              const Divider(height: 20),
              _line('KampusKar commission (5%)', Fmt.money(quote.commission)),
              _line('Driver receives (95%)', Fmt.money(quote.driverShare)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value, {bool bold = false, bool highlight = false}) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      fontSize: bold ? 16 : 14,
      color: highlight ? AppColors.primary : AppColors.ink,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style.copyWith(fontWeight: bold ? FontWeight.w700 : FontWeight.w400))),
          Text(value, style: style),
        ],
      ),
    );
  }
}

/// Summary card for a trip in history lists.
class TripCard extends StatelessWidget {
  const TripCard({super.key, required this.trip, this.onTap});

  final Trip trip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: Icon(trip.vehicleType.icon, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'To ${trip.destination}',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${Fmt.dateTime(trip.createdAt)} · ${trip.mode.label}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      StatusChip(status: trip.status),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      Fmt.money(trip.quote.perPassenger),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Icon(Icons.chevron_right, color: AppColors.muted),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Star rating; interactive when [onChanged] is provided.
class RatingBar extends StatelessWidget {
  const RatingBar({super.key, required this.rating, this.onChanged, this.size = 28});

  final int rating;
  final ValueChanged<int>? onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < rating;
        final star = Icon(
          filled ? Icons.star_rounded : Icons.star_border_rounded,
          color: AppColors.accent,
          size: size,
        );
        if (onChanged == null) return star;
        return IconButton(
          tooltip: '${i + 1} star${i == 0 ? '' : 's'}',
          onPressed: () => onChanged!(i + 1),
          icon: star,
        );
      }),
    );
  }
}

/// Driver and vehicle details shown to the passenger before boarding.
class DriverInfoCard extends StatelessWidget {
  const DriverInfoCard({super.key, required this.driver});

  final Driver driver;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: AppColors.accent.withValues(alpha: 0.2),
              child: Text(
                driver.fullName.split(' ').map((p) => p[0]).take(2).join(),
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          driver.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.verified, size: 18, color: AppColors.primary),
                    ],
                  ),
                  Text(
                    '${driver.vehicleColour} ${driver.vehicleType.label} · ${driver.plateNumber}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 18, color: AppColors.accent),
                      Text(' ${driver.rating.toStringAsFixed(1)} · ${driver.completedTrips} trips'),
                    ],
                  ),
                ],
              ),
            ),
            IconButton.filledTonal(
              tooltip: 'Call ${Fmt.phone(driver.phone)}',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Calling ${driver.fullName} on ${Fmt.phone(driver.phone)}…')),
              ),
              icon: const Icon(Icons.call),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical timeline of the trip stages.
class TripTimeline extends StatelessWidget {
  const TripTimeline({super.key, required this.status});

  final TripStatus status;

  static const _stages = [
    TripStatus.requested,
    TripStatus.accepted,
    TripStatus.inProgress,
    TripStatus.completed,
  ];

  static const _descriptions = {
    TripStatus.requested: 'Looking for an approved driver nearby',
    TripStatus.accepted: 'Driver confirmed and heading to your pickup point',
    TripStatus.inProgress: 'You are on your way',
    TripStatus.completed: 'Trip recorded – please rate your driver',
  };

  @override
  Widget build(BuildContext context) {
    final currentIndex = _stages.indexOf(status);
    return Column(
      children: List.generate(_stages.length, (i) {
        final done = i <= currentIndex;
        final isLast = i == _stages.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: done ? AppColors.primary : const Color(0xFFDDE2E0),
                  child: Icon(done ? Icons.check : Icons.circle, size: done ? 14 : 8, color: Colors.white),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 34,
                    color: i < currentIndex ? AppColors.primary : const Color(0xFFDDE2E0),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2, bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _stages[i].label,
                      style: TextStyle(
                        fontWeight: i == currentIndex ? FontWeight.w800 : FontWeight.w500,
                        color: done ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                    Text(_descriptions[_stages[i]]!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Card for a scheduled shared departure ("board and go").
class DepartureCard extends StatelessWidget {
  const DepartureCard({super.key, required this.departure, required this.onReserve, this.onCancel});

  final Departure departure;
  final VoidCallback onReserve;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final d = departure;
    final progress = d.seatsTaken / d.seatsTotal;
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
                    child: Text(
                      'Campus → ${d.destination}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                  Text(d.slot.time, style: const TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE6EAE8),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      d.isFull ? 'Full – departs when boarded' : '${d.seatsLeft} of ${d.seatsTotal} seats left · ${d.vehicleType.label}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  Text(
                    '${Fmt.money(d.farePerSeat)}/seat',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (d.reservedByMe)
                Row(
                  children: [
                    const Icon(Icons.event_seat, color: AppColors.primary, size: 20),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text('Seat reserved', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ),
                    TextButton(onPressed: onCancel, child: const Text('Cancel seat')),
                  ],
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(42)),
                    onPressed: d.isFull ? null : onReserve,
                    icon: const Icon(Icons.event_seat_outlined),
                    label: Text(d.isFull ? 'Full' : 'Reserve a seat'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
