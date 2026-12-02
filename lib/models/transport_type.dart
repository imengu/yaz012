import 'package:material_ui/material_ui.dart';

/// Uygulamada bilet satılan ulaşım türleri.
enum TransportType {
  bus(
    label: 'Otobüs',
    icon: Icons.directions_bus_rounded,
    color: Color(0xFFEF6C00),
    stationNoun: 'Otogar',
  ),
  plane(
    label: 'Uçak',
    icon: Icons.flight_rounded,
    color: Color(0xFF1E88E5),
    stationNoun: 'Havalimanı',
  ),
  train(
    label: 'Tren',
    icon: Icons.train_rounded,
    color: Color(0xFFC62828),
    stationNoun: 'Gar',
  ),
  ferry(
    label: 'Feribot',
    icon: Icons.directions_boat_filled_rounded,
    color: Color(0xFF00897B),
    stationNoun: 'İskele',
  );

  const TransportType({
    required this.label,
    required this.icon,
    required this.color,
    required this.stationNoun,
  });

  final String label;
  final IconData icon;
  final Color color;
  final String stationNoun;

  /// Bir seferde alınabilecek en fazla bilet sayısı.
  static const int maxPassengers = 5;
}
