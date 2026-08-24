import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

class SparklineChart extends StatelessWidget {
  final List<double> data;
  final bool isPositive;
  final double width;
  final double height;
  final bool showGradient;

  const SparklineChart({
    super.key,
    required this.data,
    required this.isPositive,
    this.width = 80,
    this.height = 36,
    this.showGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.length < 2) {
      return SizedBox(
        width: width,
        height: height,
        child: Center(
          child: Container(
            height: 2,
            color: (isPositive ? AppColors.gainGreen : AppColors.lossRed).withOpacity(0.3),
          ),
        ),
      );
    }

    return CustomPaint(
      size: Size(width, height),
      painter: _SparklinePainter(
        data: data,
        color: isPositive ? AppColors.gainGreen : AppColors.lossRed,
        showGradient: showGradient,
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;
  final bool showGradient;

  _SparklinePainter({
    required this.data,
    required this.color,
    required this.showGradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (data.length < 2) return;

    final minVal = data.reduce((a, b) => a < b ? a : b);
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final x = i * stepX;
      final normalizedY = (data[i] - minVal) / range;
      // Invert Y because canvas Y goes downwards
      final y = size.height - (normalizedY * (size.height * 0.8) + size.height * 0.1);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    if (showGradient) {
      final gradient = LinearGradient(
        colors: [color.withOpacity(0.35), color.withOpacity(0.0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
      final fillPaint = Paint()
        ..style = PaintingStyle.fill
        ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);
    }

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.color != color;
  }
}
