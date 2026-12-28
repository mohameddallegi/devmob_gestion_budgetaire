import 'package:intl/intl.dart';

import '../models/tx_type.dart';

final NumberFormat _money = NumberFormat('#,##0.00', 'en_US');

/// 2450 -> "2,450.00 DT"
String formatMoney(double value) => '${_money.format(value)} DT';

/// Adds the sign used in lists: "- 85.00 DT" / "+ 2,500.00 DT".
String formatSigned(double amount, TxType type) =>
    '${type == TxType.income ? '+' : '-'} ${formatMoney(amount)}';

String formatDate(DateTime d) => DateFormat('dd MMM yyyy').format(d);

String monthLabel(DateTime d) => DateFormat('MMMM yyyy').format(d);

String shortMonth(DateTime d) => DateFormat('MMM').format(d);

/// "Today", "Yesterday", a weekday for the last week, otherwise "02 Nov".
String relativeDay(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final today = DateTime(n.year, n.month, n.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Today';
  if (diff == 1) return 'Yesterday';
  if (diff > 1 && diff < 7) return DateFormat('EEEE').format(d);
  return DateFormat('dd MMM').format(d);
}

String greeting({DateTime? now}) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour < 12) return 'Good morning';
  if (hour < 18) return 'Good afternoon';
  return 'Good evening';
}

/// Parses "12.5" or "12,5". Returns null for empty, zero, negative or invalid input.
double? parseAmount(String input) {
  final value = double.tryParse(input.trim().replaceAll(',', '.'));
  if (value == null || value.isNaN || value.isInfinite || value <= 0) {
    return null;
  }
  return value;
}
