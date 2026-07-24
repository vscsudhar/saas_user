import 'package:flutter/material.dart';

class BarcodeWidget extends StatelessWidget {
  final String barcode;
  final double height;
  final double width;
  final Color color;

  const BarcodeWidget({
    Key? key,
    required this.barcode,
    this.height = 60,
    this.width = 180,
    this.color = Colors.white,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (barcode.isEmpty) {
      return Container(
        height: height,
        width: width,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.05),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
        ),
        child: const Text(
          'NO BARCODE',
          style: TextStyle(
              fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: Size(width, height),
          painter: BarcodePainter(barcode, color),
        ),
        const SizedBox(height: 4),
        Text(
          barcode,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
            color: color.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}

class BarcodePainter extends CustomPainter {
  final String data;
  final Color barColor;

  BarcodePainter(this.data, this.barColor);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    // A simple algorithmic mapping from the hash code of the string to vertical bars.
    // Ensure deterministic barcode generation for the same input string.
    final int seed = data.hashCode.abs() + 987654321;
    final String pattern = seed.toString();

    double currentX = 0;
    // Calculate total steps. Each character in pattern maps to a bar/gap pair.
    int numBars = pattern.length;
    double unitWidth = size.width / (numBars * 3.5);

    // Render leading quiet zone
    currentX += unitWidth * 1.5;

    for (int i = 0; i < numBars; i++) {
      int digit = int.tryParse(pattern[i]) ?? 3;

      // Determine bar width and gap width based on digit
      double barWidth = ((digit % 3) + 1) * unitWidth;
      double gapWidth = (((digit ~/ 3) % 3) + 1) * unitWidth;

      // Draw the bar
      if (currentX + barWidth <= size.width) {
        canvas.drawRect(
          Rect.fromLTWH(currentX, 0, barWidth, size.height),
          paint,
        );
      }
      currentX += barWidth + gapWidth;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
