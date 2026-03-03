import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

/// Result from emotion analysis
class EmotionResult {
  final String label;
  final String emoji;
  final double confidence;

  const EmotionResult({
    required this.label,
    required this.emoji,
    required this.confidence,
  });
}

/// Lighting condition classification
class LightingResult {
  final String label;
  final String icon;
  final double brightness; // 0–255 average luminance
  final LightingLevel level;

  const LightingResult({
    required this.label,
    required this.icon,
    required this.brightness,
    required this.level,
  });
}

enum LightingLevel { tooDim, good, tooBright }

/// Distance estimation
enum FaceDistance { near, medium, far }

extension FaceDistanceLabel on FaceDistance {
  String get label {
    switch (this) {
      case FaceDistance.near:
        return 'Near';
      case FaceDistance.medium:
        return 'Medium';
      case FaceDistance.far:
        return 'Far';
    }
  }

  String get icon {
    switch (this) {
      case FaceDistance.near:
        return '📍';
      case FaceDistance.medium:
        return '📏';
      case FaceDistance.far:
        return '🔭';
    }
  }
}

/// Live face data (used during camera stream)
class LiveFaceData {
  final Face face;
  final EmotionResult emotion;
  final FaceDistance distance;

  const LiveFaceData({
    required this.face,
    required this.emotion,
    required this.distance,
  });
}

/// Full analysis result after capture
class FaceAnalysisResult {
  final Face face;
  final EmotionResult emotion;
  final FaceDistance distance;
  final LightingResult lighting;
  final double processingMs;
  final double smileProbability;
  final double leftEyeOpen;
  final double rightEyeOpen;
  final double headAngleY;
  final double headAngleZ;

  FaceAnalysisResult({
    required this.face,
    required this.emotion,
    required this.distance,
    required this.lighting,
    required this.processingMs,
  })  : smileProbability = face.smilingProbability ?? 0.0,
        leftEyeOpen = face.leftEyeOpenProbability ?? 1.0,
        rightEyeOpen = face.rightEyeOpenProbability ?? 1.0,
        headAngleY = face.headEulerAngleY ?? 0.0,
        headAngleZ = face.headEulerAngleZ ?? 0.0;
}

/// Final capture payload passed to results screen
class CapturePayload {
  final Uint8List imageBytes;
  final List<FaceAnalysisResult> results;
  final LightingResult lighting;
  final double processingMs;

  const CapturePayload({
    required this.imageBytes,
    required this.results,
    required this.lighting,
    required this.processingMs,
  });

  bool get hasFaces => results.isNotEmpty;
  int get faceCount => results.length;
}
