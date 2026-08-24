import 'package:flutter/material.dart';
import 'stock_card.dart';

class StockRow extends StatelessWidget {
  final String symbol;
  const StockRow({required this.symbol, super.key});

  @override
  Widget build(BuildContext context) {
    return StockCard(symbol: symbol);
  }
}
