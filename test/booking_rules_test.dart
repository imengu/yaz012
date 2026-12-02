import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seyyah/data/mock_data.dart';
import 'package:seyyah/models/amenity.dart';
import 'package:seyyah/models/carrier.dart';
import 'package:seyyah/models/seat_layout.dart';
import 'package:seyyah/models/transport_type.dart';
import 'package:seyyah/models/trip.dart';
import 'package:seyyah/screens/seats/seat_selection_screen.dart';
import 'package:seyyah/utils/formatters.dart';

void main() {
  group('Koltuk düzeni', () {
    test('2+1 otobüste 39 koltuk var, tekli koltuğun komşusu yok', () {
      final layout = SeatLayout.bus;
      expect(layout.totalSeats, 39);
      expect(layout.neighborsOf('1'), isEmpty);
      expect(layout.neighborsOf('2'), ['3']);
      expect(layout.neighborsOf('3'), ['2']);
    });

    test('uçak koltukları sıra + harf ile adlandırılır', () {
      final layout = SeatLayout.plane;
      expect(layout.totalSeats, 120);
      expect(layout.seatById('1A'), isNotNull);
      expect(layout.seatById('20F'), isNotNull);
      expect(layout.neighborsOf('5B'), ['5A', '5C']);
      expect(layout.neighborsOf('5C'), ['5B']); // koridor tarafı
    });
  });

  group('Otobüs yan koltuk kuralı', () {
    final carrier = MockData.carriersFor(TransportType.bus).first;
    Trip tripWith(Map<String, Gender> occupied, {Carrier? c}) => Trip(
      id: 't',
      code: 'X1',
      carrier: c ?? carrier,
      from: MockData.locationById('bus-ist'),
      to: MockData.locationById('bus-ank'),
      departure: DateTime(2027),
      arrival: DateTime(2027, 1, 1, 6),
      price: 900,
      layout: SeatLayout.bus,
      occupied: occupied,
      vehicleInfo: '2+1',
    );

    test('yan koltukta karşı cins varsa seçim engellenir', () {
      final trip = tripWith({'3': Gender.female});
      expect(busSeatRuleViolation(trip, '2', Gender.male), isNotNull);
      expect(busSeatRuleViolation(trip, '2', Gender.female), isNull);
    });

    test('tekli koltukta kural uygulanmaz', () {
      final trip = tripWith({'2': Gender.female});
      expect(busSeatRuleViolation(trip, '1', Gender.male), isNull);
    });

    test('uçakta kural uygulanmaz', () {
      const planeCarrier = Carrier(
        id: 'p',
        name: 'P',
        code: 'PP',
        type: TransportType.plane,
        color: Color(0xFF000000),
        rating: 4,
        amenities: [Amenity.cabinBag],
      );
      final trip = tripWith({'3': Gender.female}, c: planeCarrier);
      expect(busSeatRuleViolation(trip, '2', Gender.male), isNull);
    });
  });

  group('Kampanyalar', () {
    test('kod büyük/küçük harf duyarsız bulunur', () {
      expect(MockData.campaignByCode(' seyyah10 ')?.percent, 10);
      expect(MockData.campaignByCode('YOKBOYLEKOD'), isNull);
    });

    test('indirim tutarı yüzdeye göre hesaplanır', () {
      final c = MockData.campaignByCode('RAYLI20')!;
      expect(c.discountFor(1000), 200);
      expect(c.onlyFor, TransportType.train);
    });
  });

  group('Biçimlendiriciler', () {
    test('Türkçe karakterler aramada sadeleşir', () {
      expect(normalizeForSearch('İstanbul'), 'istanbul');
      expect(normalizeForSearch('ÇANAKKALE'), 'canakkale');
      expect(normalizeForSearch('Gökçeada'), 'gokceada');
    });

    test('Türkçe büyük harf dönüşümü', () {
      expect(toUpperTr('Deniz Işık'), 'DENİZ IŞIK');
    });

    test('süre okunur biçimde yazılır', () {
      expect(formatDuration(const Duration(minutes: 45)), '45 dk');
      expect(formatDuration(const Duration(hours: 2)), '2 sa');
      expect(
        formatDuration(const Duration(hours: 6, minutes: 35)),
        '6 sa 35 dk',
      );
    });

    test('kart numarası 4lü gruplara ayrılır', () {
      final f = GroupedDigitsFormatter(const [4, 4, 4, 4]);
      final out = f.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '42424242424242429999'),
      );
      expect(out.text, '4242 4242 4242 4242');
    });
  });
}
