import 'package:material_ui/material_ui.dart';

/// Otobüs biletlerinde yan koltuk kuralı için yolcu cinsiyeti.
enum Gender {
  male('Erkek', Icons.male_rounded, Color(0xFF42A5F5)),
  female('Kadın', Icons.female_rounded, Color(0xFFEC407A));

  const Gender(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

class Seat {
  const Seat({
    required this.id,
    required this.label,
    required this.row,
    required this.column,
  });

  /// Benzersiz koltuk kimliği: uçakta "12C", diğerlerinde "17".
  final String id;

  /// Koltuğun üzerinde yazan kısa etiket.
  final String label;
  final int row;
  final int column;
}

/// Araçtaki koltuk dizilimi. [pattern] içinde `true` koltuk, `false` koridor demektir.
class SeatLayout {
  SeatLayout({
    required this.name,
    required this.rows,
    required this.pattern,
    this.lettered = false,
  }) {
    _build();
  }

  final String name;
  final int rows;
  final List<bool> pattern;

  /// Uçaklardaki gibi sıra numarası + harf ile adlandırma.
  final bool lettered;

  late final List<List<Seat?>> grid;
  final Map<String, Seat> _byId = {};

  static final bus = SeatLayout(
    name: '2+1',
    rows: 13,
    pattern: const [true, false, true, true],
  );
  static final plane = SeatLayout(
    name: '3+3',
    rows: 20,
    pattern: const [true, true, true, false, true, true, true],
    lettered: true,
  );
  static final trainEconomy = SeatLayout(
    name: '2+2',
    rows: 14,
    pattern: const [true, true, false, true, true],
  );
  static final trainBusiness = SeatLayout(
    name: '2+1',
    rows: 10,
    pattern: const [true, false, true, true],
  );
  static final ferry = SeatLayout(
    name: '2+2+2',
    rows: 12,
    pattern: const [true, true, false, true, true, false, true, true],
  );

  void _build() {
    const letters = 'ABCDEFGHJK';
    var counter = 1;
    grid = List.generate(rows, (r) {
      var letterIndex = 0;
      return List<Seat?>.generate(pattern.length, (c) {
        if (!pattern[c]) return null;
        final Seat seat;
        if (lettered) {
          final letter = letters[letterIndex++];
          seat = Seat(id: '${r + 1}$letter', label: letter, row: r, column: c);
        } else {
          final number = '${counter++}';
          seat = Seat(id: number, label: number, row: r, column: c);
        }
        _byId[seat.id] = seat;
        return seat;
      });
    });
  }

  int get totalSeats => _byId.length;

  Iterable<Seat> get seats => _byId.values;

  Seat? seatById(String id) => _byId[id];

  /// Arada koridor olmadan bitişik olan koltuklar.
  List<String> neighborsOf(String id) {
    final seat = _byId[id];
    if (seat == null) return const [];
    final row = grid[seat.row];
    return [
      for (final dc in const [-1, 1])
        if (seat.column + dc >= 0 &&
            seat.column + dc < row.length &&
            row[seat.column + dc] != null)
          row[seat.column + dc]!.id,
    ];
  }
}
