import 'package:material_ui/material_ui.dart';

import '../../models/seat_layout.dart';
import '../../models/transport_type.dart';
import '../../models/trip.dart';

/// Aracın koltuk planını çizer.
class SeatMap extends StatelessWidget {
  const SeatMap({
    super.key,
    required this.trip,
    required this.selected,
    required this.selectedGenders,
    required this.onSeatTap,
  });

  final Trip trip;
  final List<String> selected;
  final Map<String, Gender> selectedGenders;
  final ValueChanged<Seat> onSeatTap;

  static const seatSize = 40.0;
  static const gap = 6.0;
  static const aisle = 26.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final layout = trip.layout;
    final isPlane = trip.type == TransportType.plane;

    return Container(
      padding: EdgeInsets.fromLTRB(16, isPlane ? 56 : 16, 16, 20),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(isPlane ? 140 : 28),
          bottom: const Radius.circular(28),
        ),
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FrontIndicator(type: trip.type),
          const SizedBox(height: 14),
          if (layout.lettered) _letterHeader(context),
          for (var r = 0; r < layout.rows; r++)
            Padding(
              padding: const EdgeInsets.only(bottom: gap),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final seat in layout.grid[r])
                    if (seat == null)
                      SizedBox(
                        width: aisle,
                        child: layout.lettered
                            ? Text(
                                '${r + 1}',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              )
                            : null,
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: gap / 2,
                        ),
                        child: _SeatTile(
                          seat: seat,
                          color: trip.type.color,
                          showGender: trip.type == TransportType.bus,
                          selected: selected.contains(seat.id),
                          selectedGender: selectedGenders[seat.id],
                          occupiedBy: trip.occupied[seat.id],
                          isOccupied: trip.occupied.containsKey(seat.id),
                          onTap: () => onSeatTap(seat),
                        ),
                      ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _letterHeader(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      fontWeight: FontWeight.w800,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final seat in trip.layout.grid.first)
            if (seat == null)
              const SizedBox(width: aisle)
            else
              SizedBox(
                width: seatSize + gap,
                child: Text(
                  seat.label,
                  textAlign: TextAlign.center,
                  style: style,
                ),
              ),
        ],
      ),
    );
  }
}

class _FrontIndicator extends StatelessWidget {
  const _FrontIndicator({required this.type});

  final TransportType type;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (icon, label) = switch (type) {
      TransportType.bus => (Icons.album_outlined, 'Şoför · Ön kapı'),
      TransportType.plane => (Icons.airline_seat_flat_rounded, 'Kokpit'),
      TransportType.train => (Icons.door_sliding_outlined, 'Vagon girişi'),
      TransportType.ferry => (Icons.anchor_rounded, 'Pruva · Ana salon'),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _SeatTile extends StatelessWidget {
  const _SeatTile({
    required this.seat,
    required this.color,
    required this.showGender,
    required this.selected,
    required this.selectedGender,
    required this.occupiedBy,
    required this.isOccupied,
    required this.onTap,
  });

  final Seat seat;
  final Color color;
  final bool showGender;
  final bool selected;
  final Gender? selectedGender;
  final Gender? occupiedBy;
  final bool isOccupied;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color background;
    Color foreground;
    Color border;
    Widget child;

    if (selected) {
      background = color;
      foreground = Colors.white;
      border = color;
      child = showGender && selectedGender != null
          ? Icon(selectedGender!.icon, size: 20, color: foreground)
          : Text(
              seat.label,
              style: TextStyle(color: foreground, fontWeight: FontWeight.w800),
            );
    } else if (isOccupied) {
      if (showGender && occupiedBy != null) {
        background = occupiedBy!.color.withValues(alpha: 0.18);
        foreground = occupiedBy!.color;
        border = occupiedBy!.color.withValues(alpha: 0.4);
        child = Icon(occupiedBy!.icon, size: 20, color: foreground);
      } else {
        background = scheme.surfaceContainerHighest;
        foreground = scheme.outline;
        border = scheme.surfaceContainerHighest;
        child = Icon(Icons.close_rounded, size: 18, color: foreground);
      }
    } else {
      background = Colors.transparent;
      foreground = scheme.onSurface;
      border = scheme.outline.withValues(alpha: 0.5);
      child = Text(
        seat.label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
      );
    }

    final status = selected
        ? 'seçili'
        : isOccupied
        ? 'dolu'
        : 'boş';
    return Semantics(
      button: true,
      label: 'Koltuk ${seat.id}, $status',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: SeatMap.seatSize,
          height: SeatMap.seatSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: background,
            border: Border.all(color: border, width: 1.5),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(12),
              bottom: Radius.circular(6),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Koltuk renklerinin açıklaması.
class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key, required this.type});

  final TransportType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget item(
      Color fill,
      Color border,
      String label, {
      IconData? icon,
      Color? iconColor,
    }) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: fill,
              border: Border.all(color: border, width: 1.5),
              borderRadius: BorderRadius.circular(5),
            ),
            child: icon == null ? null : Icon(icon, size: 12, color: iconColor),
          ),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      );
    }

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        item(Colors.transparent, scheme.outline.withValues(alpha: 0.5), 'Boş'),
        item(type.color, type.color, 'Seçili'),
        if (type == TransportType.bus) ...[
          item(
            Gender.male.color.withValues(alpha: 0.18),
            Gender.male.color.withValues(alpha: 0.4),
            'Dolu (Erkek)',
            icon: Gender.male.icon,
            iconColor: Gender.male.color,
          ),
          item(
            Gender.female.color.withValues(alpha: 0.18),
            Gender.female.color.withValues(alpha: 0.4),
            'Dolu (Kadın)',
            icon: Gender.female.icon,
            iconColor: Gender.female.color,
          ),
        ] else
          item(
            scheme.surfaceContainerHighest,
            scheme.surfaceContainerHighest,
            'Dolu',
            icon: Icons.close_rounded,
            iconColor: scheme.outline,
          ),
      ],
    );
  }
}
