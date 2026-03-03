import 'package:camera/camera.dart';
import '../models/face_analysis_result.dart';

/// Estimates ambient lighting by sampling the luminance (Y) plane of a
/// raw camera image. Samples every [_step]th byte to stay under ~1 ms.
class LightingAnalyzer {
  LightingAnalyzer._();

  static const int _step = 8; // sample every 8th pixel

  /// Analyzes [image] and returns a [LightingResult].
  static LightingResult analyze(CameraImage image) {
    try {
      // Luminance is always the first plane (Y) regardless of format.
      final yPlane = image.planes[0].bytes;
      double total = 0;
      int count = 0;

      for (int i = 0; i < yPlane.length; i += _step) {
        total += yPlane[i];
        count++;
      }

      final avg = count > 0 ? total / count : 128.0;

      if (avg < 55) {
        return LightingResult(
          label: 'Too Dim',
          icon: '🌑',
          brightness: avg,
          level: LightingLevel.tooDim,
        );
      } else if (avg > 205) {
        return LightingResult(
          label: 'Too Bright',
          icon: '💡',
          brightness: avg,
          level: LightingLevel.tooBright,
        );
      } else {
        return LightingResult(
          label: 'Good',
          icon: '☀️',
          brightness: avg,
          level: LightingLevel.good,
        );
      }
    } catch (_) {
      return const LightingResult(
        label: 'Unknown',
        icon: '❓',
        brightness: 128,
        level: LightingLevel.good,
      );
    }
  }
}
