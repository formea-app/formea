library;

import 'package:board_core/board_core.dart';
import 'package:board_view/board_view.dart';
import 'package:flutter/material.dart';

import '../l10n/generated/board_l10n.dart';
import '../theme/board_theme.dart';
import '../widgets/chrome_button.dart';
import '../widgets/surfaces.dart';

String markerLabel(BoardL10n l, Marker m) => switch (m) {
  Marker.none => l.markerNone,
  Marker.arrow => l.markerArrow,
  Marker.arrowOpen => l.markerArrowOpen,
  Marker.triangle => l.markerTriangle,
  Marker.triangleOpen => l.markerTriangleOpen,
  Marker.diamond => l.markerDiamond,
  Marker.diamondOpen => l.markerDiamondOpen,
  Marker.circle => l.markerCircle,
  Marker.circleOpen => l.markerCircleOpen,
  Marker.bar => l.markerBar,
  Marker.crowOne => l.markerCrowOne,
  Marker.crowMany => l.markerCrowMany,
  Marker.crowOneOrMany => l.markerCrowOneOrMany,
  Marker.crowZeroOrOne => l.markerCrowZeroOrOne,
  Marker.crowZeroOrMany => l.markerCrowZeroOrMany,
  Marker.slash => l.markerSlash,
};

class MarkerPicker extends StatelessWidget {
  const MarkerPicker({
    super.key,
    required this.selected,
    required this.atStart,
    required this.onSelected,
  });

  final Marker? selected;

  final bool atStart;

  final ValueChanged<Marker> onSelected;

  @override
  Widget build(BuildContext context) {
    final l = BoardL10n.of(context);
    return SizedBox(
      width: 4 * 46 + 6,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(atStart ? l.startMarkerLabel : l.endMarkerLabel),
          Wrap(
            spacing: 2,
            runSpacing: 2,
            children: [
              for (final m in Marker.values)
                ChromeButton(
                  tooltip: markerLabel(l, m),
                  width: 44,
                  selected: m == selected,
                  onPressed: () => onSelected(m),
                  child: MarkerGlyph(marker: m, atStart: atStart),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class MarkerGlyph extends StatelessWidget {
  const MarkerGlyph({
    super.key,
    required this.marker,
    this.atStart = false,
    this.size = const Size(32, 16),
  });

  final Marker marker;

  final bool atStart;

  final Size size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: size,
    painter: _MarkerPainter(marker, atStart, BoardTheme.of(context)),
  );
}

class _MarkerPainter extends CustomPainter {
  _MarkerPainter(this.marker, this.atStart, this.theme);

  final Marker marker;
  final bool atStart;
  final BoardTheme theme;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 1.5;
    final y = size.height / 2;
    final tipX = atStart ? 2.0 : size.width - 2;
    final tailX = atStart ? size.width - 2 : 2.0;
    final dir = Vec2(atStart ? -1 : 1, 0);
    final geometry = markerGeometry(marker, Vec2(tipX, y), dir, width);
    final stroke = StrokeSpec(color: fromUiColor(theme.text), width: width);
    final lineEnd = tipX - dir.x * (geometry?.inset ?? 0);
    canvas.drawLine(
      Offset(tailX, y),
      Offset(lineEnd, y),
      strokePaint(stroke, roundJoins: true, roundCaps: true),
    );
    if (geometry == null) return;
    final path = toUiPath(geometry.path);
    if (geometry.filled) {
      canvas.drawPath(path, Paint()..color = theme.text);
    } else {
      if (geometry.hollow) {
        canvas.drawPath(path, Paint()..color = theme.chrome);
      }
      drawStroke(canvas, path, stroke, roundJoins: true, roundCaps: true);
    }
  }

  @override
  bool shouldRepaint(_MarkerPainter old) =>
      old.marker != marker || old.atStart != atStart || old.theme != theme;
}
