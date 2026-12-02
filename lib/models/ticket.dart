import 'seat_layout.dart';
import 'search_query.dart';
import 'trip.dart';

class Passenger {
  const Passenger({required this.fullName, required this.seatId, this.gender});

  final String fullName;
  final String seatId;
  final Gender? gender;
}

enum TicketStatus { active, cancelled }

/// Satın alınmış bilet.
class Ticket {
  Ticket({
    required this.id,
    required this.pnr,
    required this.trip,
    required this.passengers,
    required this.email,
    required this.phone,
    required this.subtotal,
    required this.purchasedAt,
    this.discount = 0,
    this.promoCode,
    this.status = TicketStatus.active,
  });

  final String id;

  /// Rezervasyon kodu.
  final String pnr;
  final Trip trip;
  final List<Passenger> passengers;
  final String email;
  final String phone;
  final double subtotal;
  final double discount;
  final String? promoCode;
  final DateTime purchasedAt;
  TicketStatus status;

  double get total => subtotal - discount;

  bool get isCancelled => status == TicketStatus.cancelled;

  bool isPast([DateTime? now]) => trip.arrival.isBefore(now ?? DateTime.now());

  String get seatSummary => passengers.map((p) => p.seatId).join(', ');
}

/// Satın alma akışı boyunca ekranlar arasında taşınan taslak.
class BookingDraft {
  BookingDraft({
    required this.trip,
    required this.query,
    required this.seats,
    required this.genders,
  });

  final Trip trip;
  final SearchQuery query;
  final List<String> seats;
  final Map<String, Gender> genders;

  List<Passenger> passengers = [];
  String email = '';
  String phone = '';

  double get subtotal => trip.price * seats.length;
}
