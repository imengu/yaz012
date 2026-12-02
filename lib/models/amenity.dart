import 'package:material_ui/material_ui.dart';

/// Seferlerde sunulan hizmetler.
enum Amenity {
  wifi('Wi-Fi', Icons.wifi_rounded),
  usb('USB Şarj', Icons.usb_rounded),
  screen('Kişisel Ekran', Icons.tv_rounded),
  snack('İkram', Icons.local_cafe_rounded),
  cabinBag('8 kg Kabin Bagajı', Icons.work_outline_rounded),
  bag15('15 kg Bagaj', Icons.luggage_rounded),
  bag20('20 kg Bagaj', Icons.luggage_rounded),
  meal('Sıcak Yemek', Icons.restaurant_rounded),
  power('Priz', Icons.power_rounded),
  diningCar('Yemekli Vagon', Icons.restaurant_menu_rounded),
  carTransport('Araç Taşıma', Icons.directions_car_rounded),
  cafe('Kafeterya', Icons.coffee_rounded),
  deck('Açık Güverte', Icons.deck_rounded);

  const Amenity(this.label, this.icon);

  final String label;
  final IconData icon;
}
