import 'dart:math';
import 'package:flutter/material.dart';

class WaterLevelIndicator extends StatefulWidget {
  final double level; // 0.0 → 1.0
  final double height;
  final double width;

  const WaterLevelIndicator({
    super.key,
    required this.level,
    this.height = 140,
    this.width = double.infinity,
  });

  @override
  State<WaterLevelIndicator> createState() => _WaterLevelIndicatorState();
}

class _WaterLevelIndicatorState extends State<WaterLevelIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueAccent, width: 2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _WaterPainter(
                    animationValue: _controller.value,
                    waterLevel: widget.level,
                  ),
                  size: Size(widget.width, widget.height),
                );
              },
            ),

            // Percentage label
            Center(
              child: Text(
                "${(widget.level * 100).toInt()} %",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class _WaterPainter extends CustomPainter {
  final double animationValue;
  final double waterLevel;

  _WaterPainter({
    required this.animationValue,
    required this.waterLevel,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withOpacity(0.7)
      ..style = PaintingStyle.fill;

    final path = Path();

    final waterHeight = size.height * (1 - waterLevel);
    final waveHeight = 8.0;
    final waveLength = size.width / 1.5;

    path.moveTo(0, waterHeight);

    for (double x = 0; x <= size.width; x++) {
      final y = waterHeight +
          sin((x / waveLength * 2 * pi) +
                  (animationValue * 2 * pi)) *
              waveHeight;

      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WaterPainter oldDelegate) {
    return true;
  }
}
