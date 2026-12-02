import 'package:material_ui/material_ui.dart';

import '../../models/search_query.dart';
import '../../models/seat_layout.dart';
import '../../models/ticket.dart';
import '../../models/transport_type.dart';
import '../../models/trip.dart';
import '../../utils/formatters.dart';
import '../../widgets/common.dart';
import '../booking/passenger_screen.dart';
import 'seat_map.dart';

/// Otobüste yan koltuk kuralı: seçilen koltuğun yanındaki dolu koltukta
/// karşı cinsten bir yolcu varsa seçim engellenir.
String? busSeatRuleViolation(Trip trip, String seatId, Gender gender) {
  if (trip.type != TransportType.bus) return null;
  for (final neighbour in trip.layout.neighborsOf(seatId)) {
    final other = trip.occupied[neighbour];
    if (other != null && other != gender) {
      return 'Yan koltukta ${other.label.toLowerCase()} yolcu oturuyor. '
          'Lütfen başka bir koltuk seçin.';
    }
  }
  return null;
}

class SeatSelectionScreen extends StatefulWidget {
  const SeatSelectionScreen({
    super.key,
    required this.trip,
    required this.query,
  });

  final Trip trip;
  final SearchQuery query;

  @override
  State<SeatSelectionScreen> createState() => _SeatSelectionScreenState();
}

class _SeatSelectionScreenState extends State<SeatSelectionScreen> {
  final List<String> _selected = [];
  final Map<String, Gender> _genders = {};

  Trip get trip => widget.trip;
  int get _needed => widget.query.passengers;

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _onSeatTap(Seat seat) async {
    if (trip.occupied.containsKey(seat.id)) {
      _showMessage('${seat.id} numaralı koltuk dolu.');
      return;
    }
    if (_selected.contains(seat.id)) {
      setState(() {
        _selected.remove(seat.id);
        _genders.remove(seat.id);
      });
      return;
    }
    if (_selected.length >= _needed && _needed > 1) {
      _showMessage(
        'En fazla $_needed koltuk seçebilirsiniz. Önce bir koltuğu kaldırın.',
      );
      return;
    }

    Gender? gender;
    if (trip.type == TransportType.bus) {
      gender = await _askGender(seat);
      if (gender == null || !mounted) return;
      final violation = busSeatRuleViolation(trip, seat.id, gender);
      if (violation != null) {
        _showMessage(violation);
        return;
      }
    }

    setState(() {
      if (_selected.length >= _needed) {
        // Tek yolcuda yeni seçim eskisinin yerini alır.
        _genders.remove(_selected.removeAt(0));
      }
      _selected.add(seat.id);
      if (gender != null) _genders[seat.id] = gender;
    });
  }

  Future<Gender?> _askGender(Seat seat) {
    return showModalBottomSheet<Gender>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Koltuk ${seat.id}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Otobüs seferlerinde yan yana oturan yolcuların cinsiyet bilgisi gereklidir.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    for (final g in Gender.values) ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: g.color,
                            side: BorderSide(color: g.color, width: 1.5),
                            minimumSize: const Size(64, 64),
                          ),
                          onPressed: () => Navigator.pop(context, g),
                          icon: Icon(g.icon, size: 26),
                          label: Text(g.label),
                        ),
                      ),
                      if (g != Gender.values.last) const SizedBox(width: 12),
                    ],
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _continue() {
    final draft = BookingDraft(
      trip: trip,
      query: widget.query,
      seats: List.of(_selected),
      genders: Map.of(_genders),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PassengerScreen(draft: draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = _selected.length == _needed;

    return Scaffold(
      appBar: AppBar(title: const Text('Koltuk Seçimi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      CarrierAvatar(carrier: trip.carrier, size: 36),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          '${trip.carrier.name} · ${trip.code}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        formatShortDate(trip.departure),
                        style: theme.textTheme.labelLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TripTimeline(trip: trip),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          SeatLegend(type: trip.type),
          const SizedBox(height: 8),
          Text(
            '${trip.layout.name} düzen · ${trip.availableSeats} boş koltuk',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: SeatMap(
              trip: trip,
              selected: _selected,
              selectedGenders: _genders,
              onSeatTap: _onSeatTap,
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        color: trip.type.color,
        title: _selected.isEmpty
            ? '$_needed koltuk seçin'
            : 'Koltuk: ${_selected.join(', ')}',
        subtitle: done
            ? 'Toplam ${formatPrice(trip.price * _needed)}'
            : '${_selected.length}/$_needed seçildi · Kişi başı ${formatPrice(trip.price)}',
        buttonLabel: 'Devam Et',
        onPressed: done ? _continue : null,
      ),
    );
  }
}
