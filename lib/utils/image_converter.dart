import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_commons/google_mlkit_commons.dart';

/// Converts a [CameraImage] to an [InputImage] for ML Kit.
/// Assumes portrait orientation (camera is locked to portrait).
class ImageConverter {
  ImageConverter._();

  static InputImage? convert(CameraImage image, CameraDescription camera) {
    try {
      if (image.planes.isEmpty) return null;
      final plane = image.planes.first;
      final format = InputImageFormatValue.fromRawValue(image.format.raw);
      if (format == null) return null;

      // Sensor is typically 90° on Android, 0° on iOS
      final rotation = Platform.isIOS
          ? InputImageRotation.rotation0deg
          : _rotationFromDegrees(camera.sensorOrientation);

      return InputImage.fromBytes(
        bytes: plane.bytes,
        metadata: InputImageMetadata(
          size: Size(image.width.toDouble(), image.height.toDouble()),
          rotation: rotation,
          format: format,
          bytesPerRow: plane.bytesPerRow,
        ),
      );
    } catch (_) {
      return null;
    }
  }

  static InputImageRotation _rotationFromDegrees(int deg) {
    switch (deg) {
      case 90: return InputImageRotation.rotation90deg;
      case 180: return InputImageRotation.rotation180deg;
      case 270: return InputImageRotation.rotation270deg;
      default: return InputImageRotation.rotation0deg;
    }
  }
}
