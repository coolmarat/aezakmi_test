import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../models/drawing_point.dart';

class DrawingCanvasPainter extends CustomPainter {
  final List<DrawingStroke> strokes;
  final DrawingStroke? currentStroke;
  final Uint8List? backgroundImage;
  final ui.Image? bgImage;

  DrawingCanvasPainter({
    required this.strokes,
    this.currentStroke,
    this.backgroundImage,
    this.bgImage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (bgImage != null) {
      final srcRect = Rect.fromLTWH(
        0,
        0,
        bgImage!.width.toDouble(),
        bgImage!.height.toDouble(),
      );
      final dstRect = Rect.fromLTWH(0, 0, size.width, size.height);
      canvas.drawImageRect(bgImage!, srcRect, dstRect, Paint());
    }

    for (final stroke in strokes) {
      _drawStroke(canvas, stroke);
    }

    if (currentStroke != null) {
      _drawStroke(canvas, currentStroke!);
    }
  }

  void _drawStroke(Canvas canvas, DrawingStroke stroke) {
    if (stroke.points.isEmpty) return;

    if (stroke.points.length == 1) {
      canvas.drawCircle(
        stroke.points.first,
        stroke.paint.strokeWidth / 2,
        stroke.paint..style = PaintingStyle.fill,
      );
      return;
    }

    final path = Path();
    path.moveTo(stroke.points.first.dx, stroke.points.first.dy);

    for (int i = 1; i < stroke.points.length; i++) {
      path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
    }

    canvas.drawPath(path, stroke.paint);
  }

  @override
  bool shouldRepaint(covariant DrawingCanvasPainter oldDelegate) {
    return true;
  }
}

class DrawingCanvas extends StatefulWidget {
  final List<DrawingStroke> strokes;
  final DrawingStroke? currentStroke;
  final Uint8List? backgroundImage;
  final Function(Offset) onPanStart;
  final Function(Offset) onPanUpdate;
  final VoidCallback onPanEnd;
  final GlobalKey repaintKey;

  const DrawingCanvas({
    super.key,
    required this.strokes,
    this.currentStroke,
    this.backgroundImage,
    required this.onPanStart,
    required this.onPanUpdate,
    required this.onPanEnd,
    required this.repaintKey,
  });

  @override
  State<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<DrawingCanvas> {
  ui.Image? _bgImage;

  @override
  void initState() {
    super.initState();
    _loadBackgroundImage();
  }

  @override
  void didUpdateWidget(DrawingCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.backgroundImage != oldWidget.backgroundImage) {
      _loadBackgroundImage();
    }
  }

  Future<void> _loadBackgroundImage() async {
    if (widget.backgroundImage != null) {
      final codec = await ui.instantiateImageCodec(widget.backgroundImage!);
      final frame = await codec.getNextFrame();
      if (mounted) {
        setState(() {
          _bgImage = frame.image;
        });
      }
    } else {
      setState(() {
        _bgImage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      key: widget.repaintKey,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.canvasBackground,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: GestureDetector(
            onPanStart: (details) => widget.onPanStart(details.localPosition),
            onPanUpdate: (details) => widget.onPanUpdate(details.localPosition),
            onPanEnd: (_) => widget.onPanEnd(),
            child: CustomPaint(
              painter: DrawingCanvasPainter(
                strokes: widget.strokes,
                currentStroke: widget.currentStroke,
                backgroundImage: widget.backgroundImage,
                bgImage: _bgImage,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}
