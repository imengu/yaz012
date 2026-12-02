import 'amenity.dart';
import 'carrier.dart';
import 'location.dart';
import 'seat_layout.dart';
import 'transport_type.dart';

/// Tek bir sefer (ör. 14:30 İstanbul → Ankara otobüsü).
class Trip {
  const Trip({
    required this.id,
    required this.code,
    required this.carrier,
    required this.from,
    required this.to,
    required this.departure,
    required this.arrival,
    required this.price,
    required this.layout,
    required this.occupied,
    required this.vehicleInfo,
  });

  final String id;

  /// Sefer / uçuş numarası.
  final String code;
  final Carrier carrier;
  final Location from;
  final Location to;
  final DateTime departure;
  final DateTime arrival;

  /// Kişi başı fiyat (TL).
  final double price;
  final SeatLayout layout;

  /// Dolu koltuklar ve oturan yolcunun cinsiyeti.
  final Map<String, Gender> occupied;
  final String vehicleInfo;

  TransportType get type => carrier.type;

  List<Amenity> get amenities => carrier.amenities;

  Duration get duration => arrival.difference(departure);

  int get availableSeats => layout.totalSeats - occupied.length;

  bool hasRoomFor(int passengers) => availableSeats >= passengers;

  /// Varış kalkıştan sonraki bir güne düşüyorsa kaç gün sonra olduğu.
  int get arrivalDayOffset {
    final d = DateTime(departure.year, departure.month, departure.day);
    final a = DateTime(arrival.year, arrival.month, arrival.day);
    return a.difference(d).inDays;
  }
}
