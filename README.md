# Face Condition App

A real-time face detection and analysis Flutter application that uses Google ML Kit to analyze facial expressions, lighting conditions, and head positioning.

## Features

### 🎯 Real-Time Face Detection
- Live camera preview with bounding box overlays
- Supports multiple faces in a single frame
- Fast processing with optimized frame skipping (processes every 3rd frame for efficiency)

### 😊 Emotion Analysis
Detects and classifies emotions:
- **Happy** 😊 — Smiling face
- **Sad** 😢 — Sad expression
- **Tired** 😴 — Fatigued appearance
- **Stressed** 😰 — Tense/worried expression
- **Neutral** 😐 — No clear emotion
- Confidence percentage for each emotion

### 💡 Lighting Detection
Analyzes ambient lighting conditions:
- **Good** 🔆 — Optimal lighting for face detection
- **Too Dim** 🌙 — Insufficient light, may affect accuracy
- **Too Bright** ⚡ — Excessive light, may cause glare

### 📏 Face Distance Estimation
Estimates proximity to camera:
- **Near** 📍 — Face very close to camera
- **Medium** 📏 — Optimal distance
- **Far** 🔭 — Face far from camera

### 📊 Detailed Metrics
- **Smile Probability** — Confidence of smiling
- **Eye Open Detection** — Left and right eye openness
- **Head Pose** — Yaw and roll angles
- **Processing Time** — Frame analysis duration in milliseconds

### 📸 Capture & Analyze
- Tap to capture a photo while viewing live preview
- Instant analysis of captured image
- Full-screen results display with all metrics
- Retake button to try again

## UI Design

Minimal, dark-themed Ollama-inspired interface:
- Pure black background (`#000000`)
- Subtle grey accents (`#1A1A1A`, `#2E2E2E`)
- White text
- Clean, distraction-free layouts
- Smooth fade transitions between screens

## Tech Stack

### Dependencies
- **Flutter** — UI framework
- **camera** `^0.10.5+5` — Camera stream and photo capture
- **google_mlkit_face_detection** `^0.9.0` — ML Kit face detection
- **google_mlkit_commons** `^0.6.0` — ML Kit utilities
- **permission_handler** `^11.3.1` — Runtime camera permissions
- **get** `^4.6.6` — State management and routing (GetX)

### Platform Requirements
- **Android** — minSdk 21, compileSdk as per Flutter config
- **iOS** — Deployment target 15.5+

## Getting Started

### Prerequisites
- Flutter SDK `^3.11.0`
- Dart SDK (bundled with Flutter)
- Android SDK or Xcode (for iOS)
- Physical device or emulator with camera

### Installation

1. **Clone or open project**
   ```bash
   cd face_condition_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure platform-specific settings** (if not already done)
   - **Android**: `minSdk = 21` in `android/app/build.gradle.kts`
   - **iOS**: Pod update with minimum deployment target 15.5

4. **Run the app**
   ```bash
   flutter run
   ```

## App Flow

1. **Splash Screen** (1.8s)
   - Animated fade-in with scale effect
   - Branding moment

2. **Home Screen**
   - Feature overview with emoji icons
   - "Start Capturing" button

3. **Camera Screen**
   - Live preview with real-time face detection
   - Bounding box overlays with emotion emoji and distance label
   - FPS and lighting indicator (if multiple faces detected: face count)
   - Tap anywhere to capture

4. **Results Screen**
   - Captured photo thumbnail
   - Meta information (processing time, lighting, face count)
   - Per-face analysis cards:
     - Emotion hero (large emoji + label + confidence)
     - Metrics section (smile, eye openness with progress bars)
     - Info tiles (yaw, roll, distance)
   - Retake button to return to camera

## Performance Optimizations

- **Low Resolution Capture** — `ResolutionPreset.low` for faster processing
- **Frame Skipping** — Processes every 3rd frame to reduce CPU load
- **Throttled Analysis** — Lighting analysis runs every 45th frame
- **Efficient Image Conversion** — Minimal color space conversions
- **No FPS Counter** — Removed overhead; uses processing time metrics instead

## Permissions

The app requests:
- **Camera** — For live preview and photo capture
- Permission is requested at runtime on app launch

## File Structure

```
lib/
├── main.dart                              # App entry point
├── screens/
│   ├── splash_screen.dart                # Splash animation
│   ├── home_screen.dart                  # Feature overview
│   ├── camera_screen.dart                # Live preview & capture
│   └── results_screen.dart               # Analysis results
├── controllers/
│   └── camera_controller.dart            # GetX controller for camera logic
├── models/
│   └── face_analysis_result.dart         # Data models (EmotionResult, etc.)
├── utils/
│   ├── image_converter.dart              # CameraImage to InputImage
│   ├── emotion_analyzer.dart             # Emotion classification
│   ├── lighting_analyzer.dart            # Lighting detection
│   └── face_distance_estimator.dart      # Distance calculation
├── widgets/
│   ├── face_overlay_painter.dart         # Custom painter for bounding boxes
│   ├── emoji_overlay.dart                # Emoji rendering widget
│   └── stats_bar.dart                    # Processing metrics display
└── theme/
    └── app_theme.dart                    # Dark theme configuration
```

## Troubleshooting

### Camera Not Working
- Ensure camera permission is granted in app settings
- On Android, check `CAMERA` permission in `AndroidManifest.xml`
- On iOS, verify `NSCameraUsageDescription` in `Info.plist`

### Low Detection Accuracy
- Ensure good lighting (not too dim, not too bright)
- Keep face centered in frame at medium distance
- Stable device positioning for best results

### App Crashes
- Run `flutter clean` and `flutter pub get`
- Rebuild: `flutter run --release`
- Check device logs: `flutter logs`

## Development

### Running Analysis
```bash
flutter analyze lib
```

### Building Release
```bash
# Android
flutter build apk --release

# iOS
flutter build ipa
```

### Code Structure
- Controllers use GetX for reactive state management
- Screens are StatelessWidgets listening to controller observables via `Obx`
- Custom painters handle face overlay rendering
- Theme colors centralized in `AppTheme`

## Future Enhancements

- [ ] Record video with analysis overlay
- [ ] Export results as JSON/PDF
- [ ] Batch photo analysis
- [ ] Emotion history tracking
- [ ] Multi-face comparison
- [ ] Customizable lighting thresholds

## License

This project is created for GSOC 2026. See LICENSE file for details.

## Support

For issues or feature requests, please open an issue in the project repository.

---

**Built with Flutter & Google ML Kit** ✨
