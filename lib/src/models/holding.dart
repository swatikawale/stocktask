import 'package:decimal/decimal.dart';

class Holding {
  String symbol;
  Decimal qty;
  Decimal avgPrice;

  Holding({required this.symbol, required this.qty, required this.avgPrice});

  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'qty': qty.toString(),
    'avgPrice': avgPrice.toString(),
  };

  factory Holding.fromJson(Map<String, dynamic> j) => Holding(
    symbol: j['symbol'],
    qty: Decimal.parse(j['qty']),
    avgPrice: Decimal.parse(j['avgPrice']),
  );
}
