import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/models.dart';
import '../../routes/app_router.dart';
import '../../services/fare_calculator.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../utils/validators.dart';
import '../../widgets/widgets.dart';

/// Screen 7 – Book a ride: pickup, destination, vehicle, private/shared,
/// with a live fare estimate.
class BookRideScreen extends StatefulWidget {
  const BookRideScreen({super.key, this.prefill});

  /// Optional values passed from "Book again" on Trip Details.
  final BookingPrefill? prefill;

  @override
  State<BookRideScreen> createState() => _BookRideScreenState();
}

class _BookRideScreenState extends State<BookRideScreen> {
  final _formKey = GlobalKey<FormState>();
  final _distance = TextEditingController();
  final _note = TextEditingController();

  String? _pickup;
  String? _destination;
  VehicleType _vehicle = VehicleType.taxi;
  RideMode _mode = RideMode.private;
  int _passengers = 2;

  @override
  void initState() {
    super.initState();
    final p = widget.prefill;
    if (p?.vehicleType != null) _vehicle = p!.vehicleType!;
    if (p?.destination != null && SampleData.destinations.containsKey(p!.destination)) {
      _setDestination(p.destination);
    }
  }

  @override
  void dispose() {
    _distance.dispose();
    _note.dispose();
    super.dispose();
  }

  void _setDestination(String? value) {
    _destination = value;
    final km = SampleData.destinations[value];
    if (km != null) _distance.text = km.toStringAsFixed(km % 1 == 0 ? 0 : 1);
  }

  double get _km => double.tryParse(_distance.text.trim()) ?? 0;

  FareQuote _quoteFor(VehicleType type) => FareCalculator.quote(
        vehicleType: type,
        distanceKm: _km,
        mode: _mode,
        passengers: _passengers,
      );

  void _continue() {
    if (!_formKey.currentState!.validate()) return;
    final request = BookingRequest(
      pickup: _pickup!,
      destination: _destination!,
      quote: _quoteFor(_vehicle),
      note: _note.text.trim().isEmpty ? null : _note.text.trim(),
    );
    Navigator.pushNamed(context, AppRoutes.confirmRide, arguments: request);
  }

  @override
  Widget build(BuildContext context) {
    // Keep passenger count within the selected vehicle's safe seat limit.
    if (_passengers > _vehicle.seats) _passengers = _vehicle.seats;
    final hasDistance = Validators.distanceKm(_distance.text) == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Book a ride')),
      body: FormPage(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppDropdownField<String>(
                label: 'Pickup point',
                icon: Icons.my_location,
                value: _pickup,
                items: SampleData.pickupPoints,
                itemLabel: (s) => s,
                onChanged: (v) => setState(() => _pickup = v),
              ),
              AppDropdownField<String>(
                label: 'Destination',
                icon: Icons.place_outlined,
                value: _destination,
                items: SampleData.destinations.keys.toList(),
                itemLabel: (s) => s,
                onChanged: (v) => setState(() => _setDestination(v)),
              ),
              AppTextField(
                controller: _distance,
                label: 'Estimated distance (km)',
                icon: Icons.route_outlined,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                helperText: 'Filled from the destination; GPS will set this in the live app',
                validator: Validators.distanceKm,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 4),
              Text('Ride type', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<RideMode>(
                segments: const [
                  ButtonSegment(value: RideMode.private, label: Text('Private'), icon: Icon(Icons.person_outline)),
                  ButtonSegment(value: RideMode.shared, label: Text('Shared'), icon: Icon(Icons.groups)),
                ],
                selected: {_mode},
                onSelectionChanged: (s) => setState(() => _mode = s.first),
              ),
              const SizedBox(height: 6),
              Text(_mode.description, style: Theme.of(context).textTheme.bodySmall),
              if (_mode == RideMode.shared) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Row(
                      children: [
                        const Icon(Icons.groups, color: AppColors.primary),
                        const SizedBox(width: 10),
                        const Expanded(child: Text('Passengers sharing')),
                        IconButton(
                          tooltip: 'Fewer passengers',
                          onPressed: _passengers > 2 ? () => setState(() => _passengers--) : null,
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        Text('$_passengers', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                        IconButton(
                          tooltip: 'More passengers',
                          onPressed: _passengers < _vehicle.seats ? () => setState(() => _passengers++) : null,
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  'Max ${_vehicle.seats} passengers in a ${_vehicle.label.toLowerCase()} (safe seating limit).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SectionHeader(title: 'Choose a vehicle'),
              ...VehicleType.values.map((type) => VehicleOptionCard(
                    type: type,
                    selected: _vehicle == type,
                    price: hasDistance ? _quoteFor(type).perPassenger : 0,
                    onTap: () => setState(() => _vehicle = type),
                  )),
              const SizedBox(height: 8),
              AppTextField(
                controller: _note,
                label: 'Note for driver (optional)',
                hint: 'e.g. I am wearing a red jacket',
                icon: Icons.chat_bubble_outline,
                maxLength: 100,
                textInputAction: TextInputAction.done,
              ),
              if (hasDistance) ...[
                const SectionHeader(title: 'Fare estimate'),
                FareBreakdownCard(quote: _quoteFor(_vehicle)),
                const SizedBox(height: 6),
                Text(
                  'Planning fares (base + per km). Minimum fare is ${Fmt.money(FareCalculator.minimumFare(_vehicle))}.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 20),
              PrimaryButton(label: 'Review booking', icon: Icons.arrow_forward, onPressed: _continue),
            ],
          ),
        ),
      ),
    );
  }
}
