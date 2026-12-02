// Uygulama ikonunu (1024x1024 PNG) kodla çizer.
// Çalıştırmak için: flutter test tool/app_icon_test.dart
// Çıktı: assets/icon/app_icon.png
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uygulama ikonunu üret', () async {
    const size = 1024.0;
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    _paintIcon(canvas, size);
    final image = await recorder.endRecording().toImage(1024, 1024);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('assets/icon/app_icon.png')..createSync(recursive: true);
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void _paintIcon(ui.Canvas canvas, double s) {
  const indigoDark = ui.Color(0xFF1E1B4B);
  const indigo = ui.Color(0xFF4338CA);
  const orange = ui.Color(0xFFEF6C00);
  const white = ui.Color(0xFFFFFFFF);

  // Arka plan
  canvas.drawRect(
    ui.Rect.fromLTWH(0, 0, s, s),
    ui.Paint()
      ..shader = ui.Gradient.linear(
        const ui.Offset(0, 0),
        ui.Offset(s, s),
        [indigoDark, indigo, const ui.Color(0xFF7C3AED)],
        [0, 0.6, 1],
      ),
  );

  // Arkadaki büyük, soluk daire
  canvas.drawCircle(
    ui.Offset(s * 0.82, s * 0.18),
    s * 0.28,
    ui.Paint()..color = const ui.Color(0x14FFFFFF),
  );

  canvas.save();
  canvas.translate(s / 2, s / 2);
  canvas.rotate(-12 * math.pi / 180);

  // Bilet gövdesi (kenarlarda yarım daire oyuklar)
  const w = 640.0;
  const h = 400.0;
  final body = ui.Path()
    ..addRRect(
      ui.RRect.fromRectAndRadius(
        const ui.Rect.fromLTWH(-w / 2, -h / 2, w, h),
        const ui.Radius.circular(56),
      ),
    );
  const notchX = w / 2 - 170;
  final notches = ui.Path()
    ..addOval(
      ui.Rect.fromCircle(center: const ui.Offset(notchX, -h / 2), radius: 42),
    )
    ..addOval(
      ui.Rect.fromCircle(center: const ui.Offset(notchX, h / 2), radius: 42),
    );
  final ticket = ui.Path.combine(ui.PathOperation.difference, body, notches);

  canvas.drawPath(
    ticket.shift(const ui.Offset(0, 22)),
    ui.Paint()
      ..color = const ui.Color(0x55000000)
      ..maskFilter = const ui.MaskFilter.blur(ui.BlurStyle.normal, 28),
  );
  canvas.drawPath(ticket, ui.Paint()..color = white);

  // Delikli ayraç
  final dash = ui.Paint()
    ..color = const ui.Color(0xFFC7C9E8)
    ..strokeWidth = 12
    ..strokeCap = ui.StrokeCap.round;
  for (var y = -h / 2 + 70; y < h / 2 - 60; y += 44) {
    canvas.drawLine(ui.Offset(notchX, y), ui.Offset(notchX, y + 18), dash);
  }

  // Rota: başlangıç halkası → kesikli yay → turuncu varış noktası
  const start = ui.Offset(-w / 2 + 110, 80);
  const end = ui.Offset(40, -70);
  canvas.drawCircle(
    start,
    30,
    ui.Paint()
      ..color = indigo
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 18,
  );
  final route = ui.Path()
    ..moveTo(start.dx + 40, start.dy - 10)
    ..quadraticBezierTo(-150, -140, end.dx - 46, end.dy + 2);
  final routePaint = ui.Paint()
    ..color = indigo
    ..style = ui.PaintingStyle.stroke
    ..strokeWidth = 16
    ..strokeCap = ui.StrokeCap.round;
  for (final metric in route.computeMetrics()) {
    for (double d = 0; d < metric.length; d += 46) {
      canvas.drawPath(
        metric.extractPath(d, math.min(d + 22, metric.length)),
        routePaint,
      );
    }
  }
  canvas.drawCircle(end, 40, ui.Paint()..color = orange);
  canvas.drawCircle(end, 15, ui.Paint()..color = white);

  // Sağdaki bilet koçanı çizgileri
  final stub = ui.Paint()
    ..color = indigo
    ..strokeWidth = 16
    ..strokeCap = ui.StrokeCap.round;
  canvas.drawLine(
    const ui.Offset(notchX + 55, -60),
    const ui.Offset(w / 2 - 55, -60),
    stub,
  );
  canvas.drawLine(
    const ui.Offset(notchX + 55, 0),
    const ui.Offset(w / 2 - 75, 0),
    stub,
  );
  canvas.drawLine(
    const ui.Offset(notchX + 55, 60),
    const ui.Offset(w / 2 - 65, 60),
    stub,
  );

  canvas.restore();
}
