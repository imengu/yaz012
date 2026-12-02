import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/mock_data.dart';
import '../data/trip_repository.dart';
import '../models/campaign.dart';
import '../models/search_query.dart';
import '../models/seat_layout.dart';
import '../models/ticket.dart';
import '../models/transport_type.dart';

/// Uygulama genelindeki durum: biletler, tema ve seçili sekme.
class AppState extends ChangeNotifier {
  AppState({TripRepository? repository, bool seedTickets = true})
    : repository = repository ?? TripRepository() {
    if (seedTickets) _seedTickets();
  }

  final TripRepository repository;
  final List<Ticket> _tickets = [];
  final _random = Random();

  ThemeMode _themeMode = ThemeMode.light;
  int _tabIndex = 0;
  bool _notifications = true;

  ThemeMode get themeMode => _themeMode;
  int get tabIndex => _tabIndex;
  bool get notifications => _notifications;

  List<Ticket> get tickets => List.unmodifiable(_tickets);

  List<Ticket> get upcomingTickets =>
      _tickets.where((t) => !t.isCancelled && !t.isPast()).toList()
        ..sort((a, b) => a.trip.departure.compareTo(b.trip.departure));

  List<Ticket> get pastTickets =>
      _tickets.where((t) => !t.isCancelled && t.isPast()).toList()
        ..sort((a, b) => b.trip.departure.compareTo(a.trip.departure));

  List<Ticket> get cancelledTickets =>
      _tickets.where((t) => t.isCancelled).toList()
        ..sort((a, b) => b.purchasedAt.compareTo(a.purchasedAt));

  double get totalSpent =>
      _tickets.where((t) => !t.isCancelled).fold(0, (sum, t) => sum + t.total);

  Ticket? ticketById(String id) {
    for (final t in _tickets) {
      if (t.id == id) return t;
    }
    return null;
  }

  void setTab(int index) {
    if (index == _tabIndex) return;
    _tabIndex = index;
    notifyListeners();
  }

  void setDarkMode(bool dark) {
    _themeMode = dark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setNotifications(bool value) {
    _notifications = value;
    notifyListeners();
  }

  /// Ödeme sonrası taslaktan bilet oluşturur ve listeye ekler.
  Ticket purchase(BookingDraft draft, {Campaign? campaign}) {
    final ticket = Ticket(
      id: 'T${DateTime.now().microsecondsSinceEpoch}',
      pnr: _generatePnr(),
      trip: draft.trip,
      passengers: List.unmodifiable(draft.passengers),
      email: draft.email,
      phone: draft.phone,
      subtotal: draft.subtotal,
      discount: campaign?.discountFor(draft.subtotal) ?? 0,
      promoCode: campaign?.code,
      purchasedAt: DateTime.now(),
    );
    _tickets.add(ticket);
    notifyListeners();
    return ticket;
  }

  void cancelTicket(String id) {
    final ticket = ticketById(id);
    if (ticket == null || ticket.isCancelled) return;
    ticket.status = TicketStatus.cancelled;
    notifyListeners();
  }

  String _generatePnr() {
    const chars = 'ABCDEFGHJKLMNPRSTUVYZ23456789';
    return List.generate(6, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  /// "Biletlerim" ekranı boş görünmesin diye örnek iki bilet ekler.
  void _seedTickets() {
    final today = DateTime.now();

    final upcomingQuery = SearchQuery(
      type: TransportType.bus,
      from: MockData.locationById('bus-ist'),
      to: MockData.locationById('bus-ank'),
      date: today.add(const Duration(days: 6)),
    );
    final upcomingTrip = repository.generate(upcomingQuery)[2];
    final freeSeats = upcomingTrip.layout.seats
        .where((s) => !upcomingTrip.occupied.containsKey(s.id))
        .toList();
    final upcomingSeat =
        (freeSeats.isEmpty
                ? upcomingTrip.layout.seats.first
                : freeSeats.firstWhere(
                    (s) => upcomingTrip.layout.neighborsOf(s.id).isEmpty,
                    orElse: () => freeSeats.first,
                  ))
            .id;
    _tickets.add(
      Ticket(
        id: 'seed-1',
        pnr: 'SY4K7M',
        trip: upcomingTrip,
        passengers: [
          Passenger(
            fullName: MockData.userName,
            seatId: upcomingSeat,
            gender: Gender.female,
          ),
        ],
        email: MockData.userEmail,
        phone: MockData.userPhone,
        subtotal: upcomingTrip.price,
        purchasedAt: today.subtract(const Duration(days: 2)),
      ),
    );

    final pastQuery = SearchQuery(
      type: TransportType.plane,
      from: MockData.locationById('pl-adb'),
      to: MockData.locationById('pl-ist'),
      date: today.subtract(const Duration(days: 18)),
    );
    final pastTrip = repository.generate(pastQuery).first;
    _tickets.add(
      Ticket(
        id: 'seed-2',
        pnr: 'GK92PA',
        trip: pastTrip,
        passengers: const [
          Passenger(fullName: MockData.userName, seatId: '7A'),
        ],
        email: MockData.userEmail,
        phone: MockData.userPhone,
        subtotal: pastTrip.price,
        discount: MockData.campaigns.first.discountFor(pastTrip.price),
        promoCode: MockData.campaigns.first.code,
        purchasedAt: today.subtract(const Duration(days: 30)),
      ),
    );
  }
}
