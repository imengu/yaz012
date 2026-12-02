import 'package:material_ui/material_ui.dart';

import 'transport_type.dart';

/// İndirim kodu ile kullanılan kampanya.
class Campaign {
  const Campaign({
    required this.code,
    required this.title,
    required this.description,
    required this.percent,
    required this.color,
    required this.icon,
    this.onlyFor,
  });

  final String code;
  final String title;
  final String description;
  final int percent;
  final Color color;
  final IconData icon;

  /// Boşsa tüm ulaşım türlerinde geçerlidir.
  final TransportType? onlyFor;

  double discountFor(double subtotal) =>
      (subtotal * percent / 100).roundToDouble();
}
