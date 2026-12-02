import 'package:material_ui/material_ui.dart';

import '../models/amenity.dart';
import '../models/campaign.dart';
import '../models/carrier.dart';
import '../models/location.dart';
import '../models/transport_type.dart';

/// Uygulamadaki tüm sabit örnek (mock) veriler.
/// Firmalar ve kampanyalar hayalidir; gerçek bir şirketi temsil etmez.
abstract final class MockData {
  // ---------------------------------------------------------------- Şehirler
  static const istanbul = City('İstanbul', 41.01, 28.97);
  static const ankara = City('Ankara', 39.93, 32.85);
  static const izmir = City('İzmir', 38.42, 27.14);
  static const antalya = City('Antalya', 36.89, 30.71);
  static const bursa = City('Bursa', 40.19, 29.06);
  static const trabzon = City('Trabzon', 41.00, 39.72);
  static const gaziantep = City('Gaziantep', 37.07, 37.38);
  static const kayseri = City('Kayseri', 38.73, 35.48);
  static const konya = City('Konya', 37.87, 32.48);
  static const eskisehir = City('Eskişehir', 39.78, 30.52);
  static const adana = City('Adana', 37.00, 35.32);
  static const bodrum = City('Bodrum', 37.03, 27.43);
  static const samsun = City('Samsun', 41.29, 36.33);
  static const erzurum = City('Erzurum', 39.90, 41.27);
  static const diyarbakir = City('Diyarbakır', 37.91, 40.24);
  static const van = City('Van', 38.50, 43.38);
  static const sivas = City('Sivas', 39.75, 37.02);
  static const denizli = City('Denizli', 37.78, 29.09);
  static const canakkale = City('Çanakkale', 40.15, 26.41);
  static const yalova = City('Yalova', 40.65, 29.27);
  static const bandirma = City('Bandırma', 40.35, 27.97);
  static const gokceada = City('Gökçeada', 40.20, 25.90);

  // ------------------------------------------------------------ Duraklar
  static const _bus = TransportType.bus;
  static const _plane = TransportType.plane;
  static const _train = TransportType.train;
  static const _ferry = TransportType.ferry;

  static const List<Location> locations = [
    // Otobüs
    Location(
      id: 'bus-ist',
      city: istanbul,
      name: 'Esenler Otogarı',
      type: _bus,
    ),
    Location(id: 'bus-ank', city: ankara, name: 'AŞTİ', type: _bus),
    Location(id: 'bus-izm', city: izmir, name: 'İzmir Otogarı', type: _bus),
    Location(id: 'bus-ant', city: antalya, name: 'Antalya Otogarı', type: _bus),
    Location(id: 'bus-brs', city: bursa, name: 'Bursa Terminali', type: _bus),
    Location(id: 'bus-trb', city: trabzon, name: 'Trabzon Otogarı', type: _bus),
    Location(
      id: 'bus-gzt',
      city: gaziantep,
      name: 'Gaziantep Otogarı',
      type: _bus,
    ),
    Location(id: 'bus-kys', city: kayseri, name: 'Kayseri Otogarı', type: _bus),
    Location(id: 'bus-kny', city: konya, name: 'Konya Otogarı', type: _bus),
    Location(
      id: 'bus-esk',
      city: eskisehir,
      name: 'Eskişehir Otogarı',
      type: _bus,
    ),
    Location(id: 'bus-adn', city: adana, name: 'Adana Otogarı', type: _bus),
    Location(id: 'bus-bdr', city: bodrum, name: 'Bodrum Otogarı', type: _bus),
    Location(id: 'bus-sms', city: samsun, name: 'Samsun Otogarı', type: _bus),
    Location(id: 'bus-den', city: denizli, name: 'Denizli Otogarı', type: _bus),
    Location(id: 'bus-svs', city: sivas, name: 'Sivas Otogarı', type: _bus),
    Location(
      id: 'bus-cnk',
      city: canakkale,
      name: 'Çanakkale Otogarı',
      type: _bus,
    ),
    Location(id: 'bus-erz', city: erzurum, name: 'Erzurum Otogarı', type: _bus),
    Location(
      id: 'bus-diy',
      city: diyarbakir,
      name: 'Diyarbakır Otogarı',
      type: _bus,
    ),

    // Uçak
    Location(
      id: 'pl-ist',
      city: istanbul,
      name: 'İstanbul Havalimanı',
      code: 'IST',
      type: _plane,
    ),
    Location(
      id: 'pl-saw',
      city: istanbul,
      name: 'Sabiha Gökçen',
      code: 'SAW',
      type: _plane,
    ),
    Location(
      id: 'pl-esb',
      city: ankara,
      name: 'Esenboğa',
      code: 'ESB',
      type: _plane,
    ),
    Location(
      id: 'pl-adb',
      city: izmir,
      name: 'Adnan Menderes',
      code: 'ADB',
      type: _plane,
    ),
    Location(
      id: 'pl-ayt',
      city: antalya,
      name: 'Antalya Havalimanı',
      code: 'AYT',
      type: _plane,
    ),
    Location(
      id: 'pl-tzx',
      city: trabzon,
      name: 'Trabzon Havalimanı',
      code: 'TZX',
      type: _plane,
    ),
    Location(
      id: 'pl-gzt',
      city: gaziantep,
      name: 'Gaziantep Havalimanı',
      code: 'GZT',
      type: _plane,
    ),
    Location(
      id: 'pl-asr',
      city: kayseri,
      name: 'Erkilet',
      code: 'ASR',
      type: _plane,
    ),
    Location(
      id: 'pl-kya',
      city: konya,
      name: 'Konya Havalimanı',
      code: 'KYA',
      type: _plane,
    ),
    Location(
      id: 'pl-cov',
      city: adana,
      name: 'Çukurova',
      code: 'COV',
      type: _plane,
    ),
    Location(
      id: 'pl-bjv',
      city: bodrum,
      name: 'Milas-Bodrum',
      code: 'BJV',
      type: _plane,
    ),
    Location(
      id: 'pl-szf',
      city: samsun,
      name: 'Çarşamba',
      code: 'SZF',
      type: _plane,
    ),
    Location(
      id: 'pl-erz',
      city: erzurum,
      name: 'Erzurum Havalimanı',
      code: 'ERZ',
      type: _plane,
    ),
    Location(
      id: 'pl-diy',
      city: diyarbakir,
      name: 'Diyarbakır Havalimanı',
      code: 'DIY',
      type: _plane,
    ),
    Location(
      id: 'pl-van',
      city: van,
      name: 'Ferit Melen',
      code: 'VAN',
      type: _plane,
    ),

    // Tren
    Location(
      id: 'tr-ist',
      city: istanbul,
      name: 'Söğütlüçeşme Garı',
      type: _train,
    ),
    Location(id: 'tr-ank', city: ankara, name: 'Ankara Garı', type: _train),
    Location(
      id: 'tr-esk',
      city: eskisehir,
      name: 'Eskişehir Garı',
      type: _train,
    ),
    Location(id: 'tr-kny', city: konya, name: 'Konya Garı', type: _train),
    Location(id: 'tr-svs', city: sivas, name: 'Sivas Garı', type: _train),
    Location(id: 'tr-kys', city: kayseri, name: 'Kayseri Garı', type: _train),
    Location(id: 'tr-izm', city: izmir, name: 'Basmane Garı', type: _train),
    Location(id: 'tr-adn', city: adana, name: 'Adana Garı', type: _train),

    // Feribot
    Location(
      id: 'fr-ist',
      city: istanbul,
      name: 'Yenikapı İskelesi',
      type: _ferry,
    ),
    Location(id: 'fr-ylv', city: yalova, name: 'Yalova İskelesi', type: _ferry),
    Location(
      id: 'fr-brs',
      city: bursa,
      name: 'Güzelyalı İskelesi',
      type: _ferry,
    ),
    Location(
      id: 'fr-bnd',
      city: bandirma,
      name: 'Bandırma Limanı',
      type: _ferry,
    ),
    Location(
      id: 'fr-cnk',
      city: canakkale,
      name: 'Çanakkale İskelesi',
      type: _ferry,
    ),
    Location(id: 'fr-gkc', city: gokceada, name: 'Kuzu Limanı', type: _ferry),
  ];

  static List<Location> locationsFor(TransportType type) =>
      locations.where((l) => l.type == type).toList();

  static Location locationById(String id) =>
      locations.firstWhere((l) => l.id == id);

  /// Verilen türde, adı geçen şehirdeki ilk durak.
  static Location? locationInCity(TransportType type, String cityName) {
    for (final l in locations) {
      if (l.type == type && l.city.name == cityName) return l;
    }
    return null;
  }

  // -------------------------------------------------------------- Firmalar
  static const List<Carrier> carriers = [
    Carrier(
      id: 'anadolu-yildizi',
      name: 'Anadolu Yıldızı',
      code: 'AY',
      type: _bus,
      color: Color(0xFFD84315),
      rating: 4.6,
      amenities: [Amenity.wifi, Amenity.usb, Amenity.screen, Amenity.snack],
    ),
    Carrier(
      id: 'mavi-yol',
      name: 'Mavi Yol Turizm',
      code: 'MY',
      type: _bus,
      color: Color(0xFF1565C0),
      rating: 4.3,
      amenities: [Amenity.wifi, Amenity.usb, Amenity.snack],
    ),
    Carrier(
      id: 'ege-ekspres',
      name: 'Ege Ekspres',
      code: 'EE',
      type: _bus,
      color: Color(0xFF00838F),
      rating: 4.1,
      amenities: [Amenity.usb, Amenity.snack],
    ),
    Carrier(
      id: 'kuzey-seyahat',
      name: 'Kuzey Seyahat',
      code: 'KS',
      type: _bus,
      color: Color(0xFF2E7D32),
      rating: 4.4,
      amenities: [Amenity.wifi, Amenity.screen, Amenity.snack],
    ),
    Carrier(
      id: 'gokada',
      name: 'Gökada Hava Yolları',
      code: 'GK',
      type: _plane,
      color: Color(0xFF283593),
      rating: 4.5,
      amenities: [Amenity.cabinBag, Amenity.bag20, Amenity.meal],
    ),
    Carrier(
      id: 'turna-air',
      name: 'Turna Air',
      code: 'TN',
      type: _plane,
      color: Color(0xFFAD1457),
      rating: 4.2,
      amenities: [Amenity.cabinBag, Amenity.bag15],
    ),
    Carrier(
      id: 'bulutjet',
      name: 'BulutJet',
      code: 'BJ',
      type: _plane,
      color: Color(0xFF0277BD),
      rating: 3.9,
      amenities: [Amenity.cabinBag],
    ),
    Carrier(
      id: 'hizray',
      name: 'HızRay',
      code: 'HR',
      type: _train,
      color: Color(0xFFB71C1C),
      rating: 4.7,
      amenities: [Amenity.wifi, Amenity.power, Amenity.diningCar],
    ),
    Carrier(
      id: 'bozkir-ekspresi',
      name: 'Bozkır Ekspresi',
      code: 'BE',
      type: _train,
      color: Color(0xFF6D4C41),
      rating: 4.2,
      amenities: [Amenity.power, Amenity.diningCar],
    ),
    Carrier(
      id: 'lodos',
      name: 'Lodos Deniz Otobüsleri',
      code: 'LD',
      type: _ferry,
      color: Color(0xFF00695C),
      rating: 4.4,
      amenities: [Amenity.cafe, Amenity.wifi],
    ),
    Carrier(
      id: 'dalga',
      name: 'Dalga Feribot',
      code: 'DF',
      type: _ferry,
      color: Color(0xFF0097A7),
      rating: 4.0,
      amenities: [Amenity.carTransport, Amenity.cafe, Amenity.deck],
    ),
  ];

  static List<Carrier> carriersFor(TransportType type) =>
      carriers.where((c) => c.type == type).toList();

  // ------------------------------------------------------ Popüler rotalar
  static const Map<TransportType, List<(String, String)>> popularRoutes = {
    TransportType.bus: [
      ('bus-ist', 'bus-ank'),
      ('bus-izm', 'bus-ant'),
      ('bus-ank', 'bus-trb'),
      ('bus-brs', 'bus-esk'),
    ],
    TransportType.plane: [
      ('pl-ist', 'pl-ayt'),
      ('pl-saw', 'pl-tzx'),
      ('pl-esb', 'pl-adb'),
      ('pl-ist', 'pl-van'),
    ],
    TransportType.train: [
      ('tr-ank', 'tr-ist'),
      ('tr-ank', 'tr-kny'),
      ('tr-esk', 'tr-ist'),
      ('tr-ank', 'tr-svs'),
    ],
    TransportType.ferry: [
      ('fr-ist', 'fr-ylv'),
      ('fr-ist', 'fr-brs'),
      ('fr-ist', 'fr-bnd'),
      ('fr-cnk', 'fr-gkc'),
    ],
  };

  /// Arama ekranı açıldığında seçili gelen rota.
  static const Map<TransportType, (String, String)> defaultRoutes = {
    TransportType.bus: ('bus-ist', 'bus-ank'),
    TransportType.plane: ('pl-ist', 'pl-ayt'),
    TransportType.train: ('tr-ank', 'tr-ist'),
    TransportType.ferry: ('fr-ist', 'fr-ylv'),
  };

  // ------------------------------------------------------------ Kampanyalar
  static const List<Campaign> campaigns = [
    Campaign(
      code: 'SEYYAH10',
      title: 'İlk yolculuğa %10',
      description: 'Tüm otobüs, uçak, tren ve feribot biletlerinde geçerli.',
      percent: 10,
      color: Color(0xFF4338CA),
      icon: Icons.celebration_rounded,
    ),
    Campaign(
      code: 'UCUS15',
      title: 'Uçuşlarda %15',
      description: 'Sadece uçak biletlerinde geçerli.',
      percent: 15,
      color: Color(0xFF1E88E5),
      icon: Icons.flight_takeoff_rounded,
      onlyFor: TransportType.plane,
    ),
    Campaign(
      code: 'RAYLI20',
      title: 'Trende %20 indirim',
      description: 'Tüm tren seferlerinde geçerli.',
      percent: 20,
      color: Color(0xFFC62828),
      icon: Icons.train_rounded,
      onlyFor: TransportType.train,
    ),
  ];

  static Campaign? campaignByCode(String code) {
    final normalized = code.trim().toUpperCase();
    for (final c in campaigns) {
      if (c.code == normalized) return c;
    }
    return null;
  }

  // ------------------------------------------------------------ Kullanıcı
  static const userName = 'Deniz Kaya';
  static const userEmail = 'deniz.kaya@ornek.com';
  static const userPhone = '532 000 00 00';

  /// "Demo verisiyle doldur" düğmesinin kullandığı örnek yolcu adları.
  static const demoNames = [
    'Deniz Kaya',
    'Ece Yıldız',
    'Mert Aydın',
    'Zeynep Çelik',
    'Can Demir',
  ];
}
