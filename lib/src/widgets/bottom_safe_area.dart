import 'package:flutter/material.dart';

class BottomSafeArea extends StatelessWidget {
  final Widget child;
  final double extra;
  const BottomSafeArea({required this.child, this.extra = 8.0, super.key});

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewPadding.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottom + extra),
      child: child,
    );
  }
}
