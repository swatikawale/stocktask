import 'package:decimal/decimal.dart';

class Order {
  final String id;
  final String symbol;
  final bool isBuy;
  final Decimal qty;
  final Decimal price;
  final DateTime timestamp;

  Order({
    required this.id,
    required this.symbol,
    required this.isBuy,
    required this.qty,
    required this.price,
  }) : timestamp = DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'isBuy': isBuy,
    'qty': qty.toString(),
    'price': price.toString(),
    'timestamp': timestamp.toIso8601String(),
  };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'],
    symbol: j['symbol'],
    isBuy: j['isBuy'],
    qty: Decimal.parse(j['qty']),
    price: Decimal.parse(j['price']),
  );
}
