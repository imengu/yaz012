import 'package:material_ui/material_ui.dart';

import '../models/carrier.dart';
import '../models/trip.dart';
import '../utils/formatters.dart';

/// Firma logosu yerine renkli, baş harfli rozet.
class CarrierAvatar extends StatelessWidget {
  const CarrierAvatar({super.key, required this.carrier, this.size = 44});

  final Carrier carrier;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            carrier.color,
            Color.lerp(carrier.color, Colors.black, 0.25)!,
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      alignment: Alignment.center,
      child: Text(
        carrier.code,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.34,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

/// Kalkış saati — süre çizgisi — varış saati satırı.
class TripTimeline extends StatelessWidget {
  const TripTimeline({super.key, required this.trip, this.large = false});

  final Trip trip;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStyle =
        (large ? theme.textTheme.headlineSmall : theme.textTheme.titleLarge)
            ?.copyWith(fontWeight: FontWeight.w800);
    final subStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final color = trip.type.color;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(formatTime(trip.departure), style: timeStyle),
              ),
              const SizedBox(height: 2),
              Text(
                trip.from.code != null
                    ? '${trip.from.code} · ${trip.from.city.name}'
                    : trip.from.city.name,
                style: subStyle?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                trip.from.name,
                style: subStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              children: [
                Text(
                  formatDuration(trip.duration),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: subStyle?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _Dot(color: color),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: color.withValues(alpha: 0.35),
                      ),
                    ),
                    Icon(trip.type.icon, size: 18, color: color),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: color.withValues(alpha: 0.35),
                      ),
                    ),
                    _Dot(color: color, filled: true),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(formatTime(trip.arrival), style: timeStyle),
                    ),
                  ),
                  if (trip.arrivalDayOffset > 0)
                    Text(
                      '+${trip.arrivalDayOffset}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                trip.to.code != null
                    ? '${trip.to.city.name} · ${trip.to.code}'
                    : trip.to.city.name,
                style: subStyle?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
              Text(
                trip.to.name,
                style: subStyle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, this.filled = false});

  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: filled ? color : Colors.transparent,
        border: Border.all(color: color, width: 2),
      ),
    );
  }
}

/// Bilet görünümündeki kesikli ayraç ve kenarlardaki yarım daire oyuklar.
class TicketDivider extends StatelessWidget {
  const TicketDivider({super.key, this.height = 24});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TicketDividerPainter(
          notchColor: theme.scaffoldBackgroundColor,
          dashColor: theme.colorScheme.outlineVariant,
        ),
      ),
    );
  }
}

class _TicketDividerPainter extends CustomPainter {
  _TicketDividerPainter({required this.notchColor, required this.dashColor});

  final Color notchColor;
  final Color dashColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.height / 2;
    final y = size.height / 2;
    final notch = Paint()..color = notchColor;
    canvas.drawCircle(Offset(0, y), radius, notch);
    canvas.drawCircle(Offset(size.width, y), radius, notch);

    final dash = Paint()
      ..color = dashColor
      ..strokeWidth = 1.5;
    const dashWidth = 6.0;
    const gap = 5.0;
    var x = radius + 6;
    while (x < size.width - radius - 6) {
      canvas.drawLine(Offset(x, y), Offset(x + dashWidth, y), dash);
      x += dashWidth + gap;
    }
  }

  @override
  bool shouldRepaint(_TicketDividerPainter old) =>
      old.notchColor != notchColor || old.dashColor != dashColor;
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 12, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer.withValues(
                  alpha: 0.6,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Etiket – değer satırı (fiyat özetleri için).
class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool emphasized;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasized
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
        : theme.textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasized
                  ? style
                  : style?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Text(value, style: style?.copyWith(color: valueColor)),
        ],
      ),
    );
  }
}

/// Ekranın altında sabit duran özet + aksiyon düğmesi çubuğu.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({
    super.key,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
  });

  final Color color;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardTheme.color,
      elevation: 12,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                ),
                onPressed: onPressed,
                child: Text(buttonLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Satın alma adımları göstergesi (Koltuk → Yolcu → Ödeme).
class BookingSteps extends StatelessWidget {
  const BookingSteps({super.key, required this.current});

  final int current;

  static const _labels = ['Koltuk', 'Yolcu', 'Ödeme'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          if (i > 0)
            Expanded(
              child: Container(
                height: 2,
                margin: const EdgeInsets.symmetric(horizontal: 6),
                color: i <= current ? scheme.primary : scheme.outlineVariant,
              ),
            ),
          CircleAvatar(
            radius: 13,
            backgroundColor: i <= current
                ? scheme.primary
                : scheme.surfaceContainerHighest,
            child: i < current
                ? Icon(Icons.check_rounded, size: 16, color: scheme.onPrimary)
                : Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: i <= current
                          ? scheme.onPrimary
                          : scheme.onSurfaceVariant,
                    ),
                  ),
          ),
          const SizedBox(width: 6),
          Text(
            _labels[i],
            style: TextStyle(
              fontSize: 13,
              fontWeight: i == current ? FontWeight.w800 : FontWeight.w500,
              color: i <= current ? scheme.onSurface : scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
