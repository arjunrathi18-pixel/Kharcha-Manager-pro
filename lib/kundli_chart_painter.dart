import 'package:flutter/material.dart';
import 'kundli_engine.dart';
import 'kundli_texts_core.dart';

// Draws a Kundli in the North Indian (diamond) or South Indian (grid) style.
class KundliChartPainter extends CustomPainter {
  final ChartView view;
  final bool north;
  final String lang;
  final Set<int> retro;
  final Color lineColor;
  final Color textColor;
  final Color accent;

  const KundliChartPainter({
    required this.view,
    required this.north,
    required this.lang,
    required this.retro,
    required this.lineColor,
    required this.textColor,
    required this.accent,
  });

  // centres of the 12 houses of the North Indian chart as fractions of the square
  static const List<Offset> _northCentres = [
    Offset(0.5, 0.25),
    Offset(0.25, 0.085),
    Offset(0.085, 0.25),
    Offset(0.25, 0.5),
    Offset(0.085, 0.75),
    Offset(0.25, 0.915),
    Offset(0.5, 0.75),
    Offset(0.75, 0.915),
    Offset(0.915, 0.75),
    Offset(0.75, 0.5),
    Offset(0.915, 0.25),
    Offset(0.75, 0.085),
  ];

  // (row, column) of each sign in the South Indian chart, Aries first
  static const List<List<int>> _southCells = [
    [0, 1], [0, 2], [0, 3], [1, 3], [2, 3], [3, 3], [3, 2], [3, 1], [3, 0], [2, 0], [1, 0], [0, 0],
  ];

  void _text(Canvas canvas, String t, Offset centre, double fontSize, Color color, {bool bold = false, double maxWidth = 100}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: TextStyle(color: color, fontSize: fontSize, fontWeight: bold ? FontWeight.w700 : FontWeight.w500, height: 1.15)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    tp.paint(canvas, Offset(centre.dx - tp.width / 2, centre.dy - tp.height / 2));
  }

  String _planetsText(List<int> ids) {
    if (ids.isEmpty) return '';
    final names = ids.map((id) => planetShort[id].of(lang) + (retro.contains(id) ? '*' : '')).toList();
    if (names.length <= 3) return names.join(' ');
    return '${names.sublist(0, 3).join(' ')}\n${names.sublist(3).join(' ')}';
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width < size.height ? size.width : size.height;
    final line = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRect(Rect.fromLTWH(0, 0, s, s), line);

    if (north) {
      canvas.drawLine(const Offset(0, 0).scale(s, s), const Offset(1, 1).scale(s, s), line);
      canvas.drawLine(const Offset(1, 0).scale(s, s), const Offset(0, 1).scale(s, s), line);
      canvas.drawLine(const Offset(0.5, 0).scale(s, s), const Offset(1, 0.5).scale(s, s), line);
      canvas.drawLine(const Offset(1, 0.5).scale(s, s), const Offset(0.5, 1).scale(s, s), line);
      canvas.drawLine(const Offset(0.5, 1).scale(s, s), const Offset(0, 0.5).scale(s, s), line);
      canvas.drawLine(const Offset(0, 0.5).scale(s, s), const Offset(0.5, 0).scale(s, s), line);
      for (var h = 1; h <= 12; h++) {
        final c = _northCentres[h - 1].scale(s, s);
        final sign = (view.lagnaSign + h - 1) % 12;
        final big = h == 1 || h == 4 || h == 7 || h == 10;
        final planets = _planetsText(view.planetsInHouse(h));
        final wide = big ? s * 0.22 : s * 0.15;
        _text(canvas, '${sign + 1}', Offset(c.dx, c.dy - (big ? s * 0.075 : s * 0.05)), s * 0.034, lineColor, maxWidth: wide);
        if (planets.isNotEmpty) {
          _text(canvas, planets, Offset(c.dx, c.dy + (big ? s * 0.02 : s * 0.015)), s * (big ? 0.042 : 0.036), textColor, bold: true, maxWidth: wide);
        }
      }
      _text(canvas, lang == 'hi' ? 'ल' : 'Asc', Offset(0.5 * s, 0.37 * s), s * 0.03, accent, bold: true, maxWidth: s * 0.2);
    } else {
      final c = s / 4;
      for (var i = 1; i < 4; i++) {
        canvas.drawLine(Offset(c * i, 0), Offset(c * i, s), line);
        canvas.drawLine(Offset(0, c * i), Offset(s, c * i), line);
      }
      // the middle 2x2 block is left empty
      final clear = Paint()..color = const Color(0x00000000);
      canvas.drawRect(Rect.fromLTWH(c, c, c * 2, c * 2), clear);
      for (var sign = 0; sign < 12; sign++) {
        final cell = _southCells[sign];
        final left = cell[1] * c;
        final top = cell[0] * c;
        final centre = Offset(left + c / 2, top + c / 2);
        _text(canvas, signShort[sign].of(lang), Offset(left + c * 0.5, top + c * 0.14), s * 0.028, lineColor, maxWidth: c * 0.95);
        final planets = _planetsText(view.planetsInHouse(view.houseOfSign(sign)));
        if (planets.isNotEmpty) {
          _text(canvas, planets, Offset(centre.dx, centre.dy + c * 0.08), s * 0.04, textColor, bold: true, maxWidth: c * 0.95);
        }
        if (sign == view.lagnaSign) {
          final mark = Paint()
            ..color = accent
            ..strokeWidth = 2;
          canvas.drawLine(Offset(left, top), Offset(left + c * 0.28, top + c * 0.28), mark);
          _text(canvas, lang == 'hi' ? 'ल' : 'Asc', Offset(left + c * 0.2, top + c * 0.82), s * 0.03, accent, bold: true, maxWidth: c * 0.5);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant KundliChartPainter old) {
    return old.view != view || old.north != north || old.lang != lang || old.retro != retro;
  }
}
