import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

import '../models/face_analysis_result.dart';

/// Positions emotion emojis above each detected face bounding box.
/// Must be placed inside a [Stack] that fills the camera preview.
class EmojiOverlay extends StatelessWidget {
  final List<LiveFaceData> faces;
  final Size imageSize;
  final CameraLensDirection lensDirection;
  final InputImageRotation rotation;
  final Size previewSize;

  const EmojiOverlay({
    super.key,
    required this.faces,
    required this.imageSize,
    required this.lensDirection,
    required this.previewSize,
    this.rotation = InputImageRotation.rotation90deg,
  });

  @override
  Widget build(BuildContext context) {
    if (faces.isEmpty || imageSize == Size.zero) return const SizedBox.shrink();

    return Stack(
      children: faces.map((data) => _buildEmoji(data)).toList(),
    );
  }

  Widget _buildEmoji(LiveFaceData data) {
    final rect = _scaleRect(data.face.boundingBox, previewSize);

    // Position emoji just above the bounding box
    double left = rect.center.dx - 22;
    double top = rect.top - 52;
    if (top < 0) top = rect.bottom + 6;

    return Positioned(
      left: left.clamp(0.0, previewSize.width - 44),
      top: top.clamp(0.0, previewSize.height - 52),
      child: _EmojiPill(data: data),
    );
  }

  Rect _scaleRect(Rect rawRect, Size widgetSize) {
    double scaleX, scaleY;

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

    if (lensDirection == CameraLensDirection.front && Platform.isAndroid) {
      final newLeft = widgetSize.width - right;
      final newRight = widgetSize.width - left;
      left = newLeft;
      right = newRight;
    }

    return Rect.fromLTRB(left, top, right, bottom);
  }
}

class _EmojiPill extends StatelessWidget {
  final LiveFaceData data;

  const _EmojiPill({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15), width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(data.emotion.emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 4),
          Text(
            data.emotion.label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}
