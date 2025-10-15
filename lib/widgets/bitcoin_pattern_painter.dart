// bitcoin_pattern_painter.dart
import 'package:flutter/material.dart';

class BitcoinPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double iconSize = 24;
    const double spacing = 50;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final bitcoinIcon = TextSpan(
      text: String.fromCharCode(Icons.currency_bitcoin.codePoint),
      style: const TextStyle(
        fontFamily: 'MaterialIcons',
        fontSize: iconSize,
        color: Colors.orangeAccent,
      ),
    );

    for (double y = -spacing; y < size.height + spacing; y += spacing) {
      for (double x = -spacing; x < size.width + spacing; x += spacing) {
        final offsetX = x + ((y ~/ spacing) % 2 == 0 ? 0 : spacing / 2);

        textPainter.text = bitcoinIcon;
        textPainter.layout();
        textPainter.paint(canvas, Offset(offsetX, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
