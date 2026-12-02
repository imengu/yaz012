import 'package:material_ui/material_ui.dart';

import 'amenity.dart';
import 'transport_type.dart';

/// Seferi düzenleyen firma. Tüm firmalar hayalidir.
class Carrier {
  const Carrier({
    required this.id,
    required this.name,
    required this.code,
    required this.type,
    required this.color,
    required this.rating,
    required this.amenities,
  });

  final String id;
  final String name;

  /// Logo yerine gösterilen kısa kod (ör. sefer numarası öneki).
  final String code;
  final TransportType type;
  final Color color;
  final double rating;
  final List<Amenity> amenities;
}
