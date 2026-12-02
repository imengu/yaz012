import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

final _price = NumberFormat.currency(
  locale: 'tr_TR',
  symbol: '₺',
  decimalDigits: 0,
);
final _time = DateFormat('HH:mm', 'tr_TR');
final _longDate = DateFormat('d MMMM y, EEEE', 'tr_TR');
final _mediumDate = DateFormat('d MMMM EEE', 'tr_TR');
final _shortDate = DateFormat('d MMM', 'tr_TR');
final _weekday = DateFormat('EEE', 'tr_TR');

String formatPrice(num value) => _price.format(value);

String formatTime(DateTime value) => _time.format(value);

String formatLongDate(DateTime value) => _longDate.format(value);

String formatMediumDate(DateTime value) => _mediumDate.format(value);

String formatShortDate(DateTime value) => _shortDate.format(value);

String formatWeekday(DateTime value) => _weekday.format(value);

String formatDuration(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes % 60;
  if (h == 0) return '$m dk';
  if (m == 0) return '$h sa';
  return '$h sa $m dk';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Bugün", "Yarın" ya da "5 Aralık Cum".
String formatRelativeDay(DateTime value, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final diff = dateOnly(value).difference(today).inDays;
  if (diff == 0) return 'Bugün';
  if (diff == 1) return 'Yarın';
  return formatMediumDate(value);
}

/// Türkçe kurallarına göre büyük harf (i → İ, ı → I).
String toUpperTr(String input) =>
    input.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

/// Türkçe karakterleri sadeleştirip küçük harfe çevirir (arama için).
String normalizeForSearch(String input) {
  const map = {
    'İ': 'i',
    'I': 'i',
    'ı': 'i',
    'Ş': 's',
    'ş': 's',
    'Ğ': 'g',
    'ğ': 'g',
    'Ü': 'u',
    'ü': 'u',
    'Ö': 'o',
    'ö': 'o',
    'Ç': 'c',
    'ç': 'c',
  };
  final buffer = StringBuffer();
  for (final char in input.split('')) {
    buffer.write(map[char] ?? char.toLowerCase());
  }
  return buffer.toString();
}

/// Rakamları belirtilen gruplara ayırarak yazar. Ör: [4,4,4,4] → "1234 5678 ..."
class GroupedDigitsFormatter extends TextInputFormatter {
  GroupedDigitsFormatter(this.groups, {this.separator = ' '});

  final List<int> groups;
  final String separator;

  int get maxDigits => groups.fold(0, (a, b) => a + b);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > maxDigits) digits = digits.substring(0, maxDigits);

    final buffer = StringBuffer();
    var index = 0;
    for (final size in groups) {
      if (index >= digits.length) break;
      if (index > 0) buffer.write(separator);
      final end = (index + size).clamp(0, digits.length);
      buffer.write(digits.substring(index, end));
      index = end;
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
