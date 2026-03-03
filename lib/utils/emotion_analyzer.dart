import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import '../models/face_analysis_result.dart';

/// Derives the emotional state from ML Kit face classification probabilities.
///
/// Priority order (highest → lowest):
///   Tired > Happy > Stressed > Sad > Neutral
class EmotionAnalyzer {
  EmotionAnalyzer._();

  static EmotionResult analyze(Face face) {
    final smile = face.smilingProbability ?? 0.0;
    final leftEye = face.leftEyeOpenProbability ?? 1.0;
    final rightEye = face.rightEyeOpenProbability ?? 1.0;
    final avgEye = (leftEye + rightEye) / 2.0;
    final headAngleY = (face.headEulerAngleY ?? 0.0).abs();

    // Tired / Sleepy — eyes closed is the strongest signal
    if (avgEye < 0.35) {
      return EmotionResult(
        label: 'Tired',
        emoji: '😴',
        confidence: 1.0 - avgEye,
      );
    }

    // Happy — clear smile
    if (smile > 0.68) {
      return EmotionResult(
        label: 'Happy',
        emoji: '😊',
        confidence: smile,
      );
    }

    // Stressed — head tilted + not smiling
    if (headAngleY > 18.0 && smile < 0.3) {
      return EmotionResult(
        label: 'Stressed',
        emoji: '😰',
        confidence: (headAngleY / 45.0).clamp(0.0, 1.0),
      );
    }

    // Sad — very low smile, almost neutral eyes
    if (smile < 0.18 && avgEye > 0.5) {
      return EmotionResult(
        label: 'Sad',
        emoji: '😢',
        confidence: 1.0 - smile,
      );
    }

    // Neutral fallback
    return EmotionResult(
      label: 'Neutral',
      emoji: '😐',
      confidence: 0.5,
    );
  }
}
