import 'package:intl/intl.dart';
import 'package:decimal/decimal.dart';

final _inr = NumberFormat.currency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 2,
);

final _compactInr = NumberFormat.compactCurrency(
  locale: 'en_IN',
  symbol: '₹',
  decimalDigits: 1,
);

String fmtPrice(Decimal d) => _inr.format(double.parse(d.toString()));
String fmtCompactPrice(Decimal d) => _compactInr.format(double.parse(d.toString()));

String fmtPct(Decimal d) => '${d.toStringAsFixed(2)}%';

String fmtSignedPct(double val) {
  final sign = val > 0 ? '+' : '';
  return '$sign${val.toStringAsFixed(2)}%';
}

String fmtSignedAmount(Decimal d) {
  final val = double.parse(d.toString());
  final sign = val > 0 ? '+' : '';
  return '$sign${_inr.format(val)}';
}

String fmtTime(DateTime dt) {
  return DateFormat('hh:mm:ss a').format(dt);
}

String fmtDateTime(DateTime dt) {
  return DateFormat('MMM dd, yyyy • hh:mm a').format(dt);
}

extension DecimalFmt on Decimal {
  String toStringAsFixed(int fractionDigits) {
    final s = toString();
    if (!s.contains('.')) return '$s.${'0' * fractionDigits}';
    final parts = s.split('.');
    final frac = (parts[1] + '0' * fractionDigits).substring(0, fractionDigits);
    return '${parts[0]}.$frac';
  }
}
