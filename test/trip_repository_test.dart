import 'package:flutter_test/flutter_test.dart';
import 'package:seyyah/data/mock_data.dart';
import 'package:seyyah/data/trip_repository.dart';
import 'package:seyyah/models/search_query.dart';
import 'package:seyyah/models/transport_type.dart';

void main() {
  final repo = TripRepository(latency: Duration.zero);
  final date = DateTime(2027, 1, 15);

  SearchQuery query(
    TransportType type,
    String from,
    String to, [
    DateTime? d,
  ]) => SearchQuery(
    type: type,
    from: MockData.locationById(from),
    to: MockData.locationById(to),
    date: d ?? date,
  );

  test('aynı arama her zaman aynı seferleri üretir', () {
    final a = repo.generate(query(TransportType.bus, 'bus-ist', 'bus-ank'));
    final b = repo.generate(query(TransportType.bus, 'bus-ist', 'bus-ank'));
    expect(
      a.map((t) => '${t.code}|${t.departure}|${t.price}'),
      b.map((t) => '${t.code}|${t.departure}|${t.price}'),
    );
  });

  test('seferler kalkış saatine göre sıralı ve tutarlı', () {
    for (final type in TransportType.values) {
      final (from, to) = MockData.defaultRoutes[type]!;
      final trips = repo.generate(query(type, from, to));
      expect(trips, isNotEmpty, reason: type.name);
      for (var i = 0; i < trips.length; i++) {
        final t = trips[i];
        expect(t.type, type);
        expect(t.arrival.isAfter(t.departure), isTrue);
        expect(t.price, greaterThan(0));
        expect(
          t.occupied.keys.every((id) => t.layout.seatById(id) != null),
          isTrue,
        );
        if (i > 0) {
          expect(!t.departure.isBefore(trips[i - 1].departure), isTrue);
        }
      }
    }
  });

  test('uzak rotada uçuş, otobüsten kısa sürer', () {
    final bus = repo.generate(query(TransportType.bus, 'bus-ist', 'bus-erz'));
    final plane = repo.generate(query(TransportType.plane, 'pl-ist', 'pl-erz'));
    final busMin = bus.map((t) => t.duration).reduce((a, b) => a < b ? a : b);
    final planeMax = plane
        .map((t) => t.duration)
        .reduce((a, b) => a > b ? a : b);
    expect(planeMax, lessThan(busMin));
  });

  test('now verilirse geçmiş seferler elenir', () {
    final q = query(TransportType.bus, 'bus-ist', 'bus-ank');
    final noon = DateTime(date.year, date.month, date.day, 12);
    final trips = repo.generate(q, now: noon);
    expect(
      trips.every(
        (t) => t.departure.isAfter(noon.add(const Duration(minutes: 30))),
      ),
      isTrue,
    );
  });

  test('stableHash platformdan bağımsız sabittir', () {
    expect(
      TripRepository.stableHash('seyyah'),
      TripRepository.stableHash('seyyah'),
    );
    expect(
      TripRepository.stableHash('a'),
      isNot(TripRepository.stableHash('b')),
    );
  });
}
