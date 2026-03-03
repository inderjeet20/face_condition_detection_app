import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// [CustomPainter] that draws white bounding boxes around all detected faces,
/// correctly scaled and mirrored to match the [CameraPreview] widget.
class FaceOverlayPainter extends CustomPainter {
  final List<Face> faces;
  final Size imageSize;
  final CameraLensDirection lensDirection;
  final InputImageRotation rotation;

  const FaceOverlayPainter({
    required this.faces,
    required this.imageSize,
    required this.lensDirection,
    this.rotation = InputImageRotation.rotation90deg,
  });

  @override
  void paint(Canvas canvas, Size widgetSize) {
    if (faces.isEmpty || imageSize == Size.zero) return;

    final boxPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = Colors.white;

    final cornerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..color = Colors.white
      ..strokeCap = StrokeCap.round;

    for (final face in faces) {
      final rect = _scaleRect(face.boundingBox, widgetSize);

      // Draw subtle full rectangle
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        boxPaint..color = Colors.white.withValues(alpha: 0.4),
      );

      // Draw bright corner accents
      _drawCorners(canvas, rect, cornerPaint);
    }
  }

  /// Scale bounding box from image space → widget space, handling rotation
  /// (Android camera frames are rotated 90°) and front camera mirroring.
  Rect _scaleRect(Rect rawRect, Size widgetSize) {
    double scaleX, scaleY;

    // Android sensors stream frames rotated 90°/270° — swap axes
    if (Platform.isAndroid &&
        (rotation == InputImageRotation.rotation90deg ||
            rotation == InputImageRotation.rotation270deg)) {
      scaleX = widgetSize.width / imageSize.height;
      scaleY = widgetSize.height / imageSize.width;
    } else {
      scaleX = widgetSize.width / imageSize.width;
      scaleY = widgetSize.height / imageSize.height;
    }

    double left = rawRect.left * scaleX;
    double top = rawRect.top * scaleY;
    double right = rawRect.right * scaleX;
    double bottom = rawRect.bottom * scaleY;

    // Mirror horizontally for front camera on Android
    if (lensDirection == CameraLensDirection.front && Platform.isAndroid) {
      final newLeft = widgetSize.width - right;
      final newRight = widgetSize.width - left;
      left = newLeft;
      right = newRight;
    }

    return Rect.fromLTRB(left, top, right, bottom);
  }

  /// Draws L-shaped corner decorations for a modern look.
  void _drawCorners(Canvas canvas, Rect rect, Paint paint) {
    const len = 16.0;

    // Top-left
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.topLeft, rect.topLeft + const Offset(0, len), paint);

    // Top-right
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.topRight, rect.topRight + const Offset(0, len), paint);

    // Bottom-left
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(len, 0), paint);
    canvas.drawLine(rect.bottomLeft, rect.bottomLeft + const Offset(0, -len), paint);

    // Bottom-right
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(-len, 0), paint);
    canvas.drawLine(rect.bottomRight, rect.bottomRight + const Offset(0, -len), paint);
  }

  @override
  bool shouldRepaint(FaceOverlayPainter oldDelegate) =>
      oldDelegate.faces != faces ||
      oldDelegate.imageSize != imageSize ||
      oldDelegate.rotation != rotation;
}
