import 'dart:math';

import '../models/carrier.dart';
import '../models/search_query.dart';
import '../models/seat_layout.dart';
import '../models/transport_type.dart';
import '../models/trip.dart';
import 'mock_data.dart';

/// Seferleri sahte (mock) olarak üreten servis.
///
/// Aynı rota + tarih + ulaşım türü için her seferinde aynı sonuçları üretir;
/// böylece uygulama gerçek bir API'ye bağlıymış gibi tutarlı davranır.
class TripRepository {
  TripRepository({this.latency = const Duration(milliseconds: 800)});

  /// Ağ gecikmesini taklit etmek için bekleme süresi.
  final Duration latency;

  Future<List<Trip>> search(SearchQuery query) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    return generate(query);
  }

  /// [now] verilirse, o andan sonraki 30 dakika içinde kalkacak ve
  /// geçmişteki seferler listeden çıkarılır.
  List<Trip> generate(SearchQuery query, {DateTime? now}) {
    final day = DateTime(query.date.year, query.date.month, query.date.day);
    final key =
        '${query.type.name}|${query.from.id}|${query.to.id}|'
        '${day.year}-${day.month}-${day.day}';
    final rnd = Random(stableHash(key));

    final carriers = MockData.carriersFor(query.type);
    final km = query.from.city.distanceTo(query.to.city);

    final count = switch (query.type) {
      TransportType.bus => 6 + rnd.nextInt(5),
      TransportType.plane => 4 + rnd.nextInt(4),
      TransportType.train => 3 + rnd.nextInt(4),
      TransportType.ferry => 3 + rnd.nextInt(4),
    };

    final usedMinutes = <int>{};
    final trips = <Trip>[];
    for (var i = 0; i < count; i++) {
      final carrier = carriers[rnd.nextInt(carriers.length)];
      int minute;
      do {
        minute = _departureMinute(query.type, rnd);
      } while (!usedMinutes.add(minute));

      final departure = day.add(Duration(minutes: minute));
      final duration = Duration(minutes: _durationMinutes(query.type, km, rnd));
      final business =
          query.type == TransportType.train && rnd.nextDouble() < 0.35;
      final layout = _layoutFor(query.type, business);

      trips.add(
        Trip(
          id: '$key|$i',
          code: _tripCode(carrier, rnd),
          carrier: carrier,
          from: query.from,
          to: query.to,
          departure: departure,
          arrival: departure.add(duration),
          price: _price(query.type, km, rnd, business),
          layout: layout,
          occupied: _occupiedSeats(layout, rnd),
          vehicleInfo: _vehicleInfo(query.type, rnd, business),
        ),
      );
    }

    trips.sort((a, b) => a.departure.compareTo(b.departure));
    if (now == null) return trips;
    final limit = now.add(const Duration(minutes: 30));
    return trips.where((t) => t.departure.isAfter(limit)).toList();
  }

  /// Bir rota için yarınki en düşük fiyat (popüler rotalar kartı için).
  double cheapestPrice(SearchQuery query) {
    final trips = generate(query);
    return trips.map((t) => t.price).reduce(min);
  }

  // ------------------------------------------------------------ yardımcılar

  /// Platformdan bağımsız, her çalıştırmada aynı sonucu veren FNV-1a özeti.
  static int stableHash(String input) {
    var hash = 0x811c9dc5;
    for (final unit in input.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash;
  }

  int _departureMinute(TransportType type, Random rnd) => switch (type) {
    TransportType.bus => 6 * 60 + rnd.nextInt(72) * 15, // 06:00 - 23:45
    TransportType.plane => 6 * 60 + rnd.nextInt(192) * 5, // 06:00 - 21:55
    TransportType.train => 6 * 60 + rnd.nextInt(32) * 30, // 06:00 - 21:30
    TransportType.ferry => 7 * 60 + rnd.nextInt(28) * 30, // 07:00 - 20:30
  };

  int _durationMinutes(TransportType type, double km, Random rnd) {
    final variation = 0.92 + rnd.nextDouble() * 0.16;
    final minutes = switch (type) {
      TransportType.bus => (km * 1.3) / 75 * 60 + 30,
      TransportType.plane => km / 9.5 + 30,
      TransportType.train => (km * 1.25) / 125 * 60 + 20,
      TransportType.ferry => (km * 1.15) / 38 * 60 + 10,
    };
    return _roundTo(minutes * variation, 5).toInt();
  }

  double _price(TransportType type, double km, Random rnd, bool business) {
    final price = switch (type) {
      TransportType.bus =>
        (200 + km * 1.3 * 1.6) * (0.9 + rnd.nextDouble() * 0.35),
      TransportType.plane => (750 + km * 2.0) * (0.75 + rnd.nextDouble() * 0.9),
      TransportType.train =>
        (220 + km * 1.5) *
            (business ? 1.65 : 1.0) *
            (0.95 + rnd.nextDouble() * 0.1),
      TransportType.ferry => (110 + km * 4.5) * (0.9 + rnd.nextDouble() * 0.25),
    };
    return _roundTo(price, 10);
  }

  SeatLayout _layoutFor(TransportType type, bool business) => switch (type) {
    TransportType.bus => SeatLayout.bus,
    TransportType.plane => SeatLayout.plane,
    TransportType.train =>
      business ? SeatLayout.trainBusiness : SeatLayout.trainEconomy,
    TransportType.ferry => SeatLayout.ferry,
  };

  String _tripCode(Carrier carrier, Random rnd) => switch (carrier.type) {
    TransportType.plane => '${carrier.code} ${1000 + rnd.nextInt(8999)}',
    TransportType.train => '${carrier.code}-${100 + rnd.nextInt(899)}',
    _ => '${carrier.code}${10 + rnd.nextInt(89)}',
  };

  String _vehicleInfo(TransportType type, Random rnd, bool business) {
    switch (type) {
      case TransportType.bus:
        const models = ['2+1 Konfor', '2+1 Suit', '2+1 Ekonomik'];
        return models[rnd.nextInt(models.length)];
      case TransportType.plane:
        const models = ['Airbus A320neo', 'Airbus A321neo', 'Boeing 737-800'];
        return models[rnd.nextInt(models.length)];
      case TransportType.train:
        return business ? 'Hızlı Tren · Business' : 'Hızlı Tren · Ekonomi';
      case TransportType.ferry:
        const models = ['Hızlı Feribot', 'Deniz Otobüsü'];
        return models[rnd.nextInt(models.length)];
    }
  }

  /// Koltukların bir kısmını rastgele doldurur. Otobüste yan yana oturanlar
  /// genelde aynı cinsiyetten olur (gerçek hayattaki kuralı taklit eder).
  Map<String, Gender> _occupiedSeats(SeatLayout layout, Random rnd) {
    final ratio = rnd.nextDouble() < 0.08
        ? 0.93
        : 0.15 + rnd.nextDouble() * 0.55;
    final occupied = <String, Gender>{};
    for (final seat in layout.seats) {
      if (rnd.nextDouble() >= ratio) continue;
      Gender? neighbourGender;
      for (final n in layout.neighborsOf(seat.id)) {
        neighbourGender ??= occupied[n];
      }
      occupied[seat.id] =
          neighbourGender ?? (rnd.nextBool() ? Gender.male : Gender.female);
    }
    return occupied;
  }

  static double _roundTo(double value, int step) =>
      (value / step).round() * step.toDouble();
}
