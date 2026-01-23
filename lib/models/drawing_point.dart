import 'package:flutter/material.dart';

class DrawingPoint {
  final Offset offset;
  final Paint paint;
  final bool isEraser;

  DrawingPoint({
    required this.offset,
    required this.paint,
    this.isEraser = false,
  });

  DrawingPoint copyWith({Offset? offset}) {
    return DrawingPoint(
      offset: offset ?? this.offset,
      paint: paint,
      isEraser: isEraser,
    );
  }

  static Paint createBrushPaint(Color color, double strokeWidth) {
    return Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;
  }

  static Paint createEraserPaint(double strokeWidth) {
    return Paint()
      ..color = Colors.white
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..blendMode = BlendMode.srcOver
      ..isAntiAlias = true;
  }
}

class DrawingStroke {
  final List<Offset> points;
  final Paint paint;
  final bool isEraser;

  DrawingStroke({
    required this.points,
    required this.paint,
    this.isEraser = false,
  });

  void addPoint(Offset point) {
    points.add(point);
  }
}
