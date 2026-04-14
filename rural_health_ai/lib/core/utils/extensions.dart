import 'package:intl/intl.dart';

extension NullableDoubleX on double? {
  String asDisplay({int fractionDigits = 1, String suffix = ''}) {
    if (this == null) {
      return '--';
    }
    return '${this!.toStringAsFixed(fractionDigits)}$suffix';
  }
}

extension DateFormattingX on DateTime {
  String asDateTimeLabel() => DateFormat('dd MMM yyyy, hh:mm a').format(this);
}

extension StringCasingX on String {
  String get titleCase {
    if (trim().isEmpty) {
      return this;
    }
    return split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }
}
