import 'package:flutter/material.dart';
import '../models/holding.dart';
import 'holding_card.dart';

class HoldingRow extends StatelessWidget {
  final Holding h;
  const HoldingRow({required this.h, super.key});

  @override
  Widget build(BuildContext context) {
    return HoldingCard(holding: h);
  }
}
