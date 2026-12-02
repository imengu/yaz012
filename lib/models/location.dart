import 'dart:math' as math;

import 'transport_type.dart';

/// Koordinatı bilinen bir şehir. Mesafe ve süre hesapları için kullanılır.
class City {
  const City(this.name, this.lat, this.lng);

  final String name;
  final double lat;
  final double lng;

  /// İki şehir arasındaki kuş uçuşu mesafe (km).
  double distanceTo(City other) {
    const earthRadiusKm = 6371.0;
    final dLat = _rad(other.lat - lat);
    final dLng = _rad(other.lng - lng);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(lat)) *
            math.cos(_rad(other.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusKm * math.asin(math.sqrt(a));
  }

  static double _rad(double deg) => deg * math.pi / 180;
}

/// Bir ulaşım türüne ait kalkış/varış noktası (otogar, havalimanı, gar, iskele).
class Location {
  const Location({
    required this.id,
    required this.city,
    required this.name,
    required this.type,
    this.code,
  });

  final String id;
  final City city;
  final String name;
  final TransportType type;

  /// Havalimanları için IATA kodu (IST, ESB...).
  final String? code;

  String get shortName => code ?? city.name;

  @override
  bool operator ==(Object other) => other is Location && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Location($id)';
}
