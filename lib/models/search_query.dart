import 'location.dart';
import 'transport_type.dart';

class SearchQuery {
  const SearchQuery({
    required this.type,
    required this.from,
    required this.to,
    required this.date,
    this.passengers = 1,
  });

  final TransportType type;
  final Location from;
  final Location to;
  final DateTime date;
  final int passengers;

  SearchQuery copyWith({DateTime? date, int? passengers}) => SearchQuery(
    type: type,
    from: from,
    to: to,
    date: date ?? this.date,
    passengers: passengers ?? this.passengers,
  );
}
