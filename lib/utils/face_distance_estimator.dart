import 'package:flutter/painting.dart';
import '../models/face_analysis_result.dart';

/// Estimates face distance from the camera based on the bounding box size
/// relative to the full image resolution.
///
///  ratio > 0.45  → Near
///  0.18 < ratio ≤ 0.45 → Medium
///  ratio ≤ 0.18  → Far
class FaceDistanceEstimator {
  FaceDistanceEstimator._();

  static FaceDistance estimate(Rect boundingBox, Size imageSize) {
    if (imageSize.width == 0 || imageSize.height == 0) {
      return FaceDistance.medium;
    }

    // Use the face width relative to image width as the primary signal.
    final ratio = boundingBox.width / imageSize.width;

    if (ratio > 0.45) return FaceDistance.near;
    if (ratio > 0.18) return FaceDistance.medium;
    return FaceDistance.far;
  }
}
