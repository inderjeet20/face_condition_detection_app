import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/camera_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/emoji_overlay.dart';
import '../widgets/face_overlay_painter.dart';
import '../widgets/stats_bar.dart';
import 'results_screen.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        body: GetBuilder<AppCameraController>(
          init: AppCameraController(),
          builder: (ctrl) => Obx(() {
            if (ctrl.isPermissionDenied.value) {
              return _PermissionDenied(onRetry: ctrl.retryPermission);
            }
            if (!ctrl.isInitialized.value) return const _Loader();
            return _CameraBody(ctrl: ctrl);
          }),
        ),
      ),
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _CameraBody extends StatelessWidget {
  final AppCameraController ctrl;
  const _CameraBody({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final camera = ctrl.cameraController!;
    final previewH = camera.value.previewSize?.height ?? 480;
    final previewW = camera.value.previewSize?.width ?? 640;

    return Stack(
      fit: StackFit.expand,
      children: [
        // â”€â”€ Camera preview â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewH,
                height: previewW,
                child: CameraPreview(camera),
              ),
            ),
          ),
        ),

        // â”€â”€ Face overlays (bounding boxes + emojis) â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        RepaintBoundary(
          child: LayoutBuilder(builder: (_, c) {
            final pSize = Size(c.maxWidth, c.maxHeight);
            return Obx(() {
              final faces = ctrl.detectedFaces;
              if (faces.isEmpty) return const SizedBox.shrink();
              final imgSize = ctrl.imageSize.value;
              final lens = ctrl.cameraDescription?.lensDirection ??
                  CameraLensDirection.front;
              return Stack(children: [
                CustomPaint(
                  painter: FaceOverlayPainter(
                    faces: faces.map((f) => f.face).toList(),
                    imageSize: imgSize,
                    lensDirection: lens,
                  ),
                  size: pSize,
                ),
                EmojiOverlay(
                  faces: faces.toList(),
                  imageSize: imgSize,
                  lensDirection: lens,
                  previewSize: pSize,
                ),
              ]);
            });
          }),
        ),

        // â”€â”€ Stats bar â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        const Positioned(top: 0, left: 0, right: 0, child: StatsBar()),

        // â”€â”€ No face hint â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        Obx(() {
          if (ctrl.detectedFaces.isEmpty && !ctrl.isCapturing.value) {
            return const _NoFaceHint();
          }
          return const SizedBox.shrink();
        }),

        // â”€â”€ Capture button â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€
        Positioned(
          bottom: 52,
          left: 0,
          right: 0,
          child: _CaptureBtn(ctrl: ctrl),
        ),
      ],
    );
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _CaptureBtn extends StatelessWidget {
  final AppCameraController ctrl;
  const _CaptureBtn({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final busy = ctrl.isCapturing.value;
      return Center(
        child: GestureDetector(
          onTap: busy
              ? null
              : () async {
                  HapticFeedback.mediumImpact();
                  final payload = await ctrl.captureAndAnalyze();
                  if (payload != null) {
                    Get.to(
                      () => ResultsScreen(payload: payload),
                      transition: Transition.fadeIn,
                      duration: const Duration(milliseconds: 280),
                    );
                  } else {
                    Get.snackbar(
                      'Analysis failed',
                      'Could not process. Try again.',
                      backgroundColor: AppTheme.card,
                      colorText: AppTheme.textPrimary,
                      snackPosition: SnackPosition.BOTTOM,
                      margin: const EdgeInsets.all(16),
                    );
                  }
                },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: busy ? AppTheme.textMuted : AppTheme.textPrimary,
              border: Border.all(
                color: AppTheme.textSecondary.withValues(alpha: 0.25),
                width: 3,
              ),
            ),
            child: busy
                ? const Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.background,
                      ),
                    ),
                  )
                : const Icon(Icons.camera_alt_rounded,
                    color: AppTheme.background, size: 28),
          ),
        ),
      );
    });
  }
}

// â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€

class _NoFaceHint extends StatelessWidget {
  const _NoFaceHint();
  @override
  Widget build(BuildContext context) => Positioned(
        bottom: 148,
        left: 0,
        right: 0,
        child: Center(
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text('No face detected',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12)),
          ),
        ),
      );
}

class _Loader extends StatelessWidget {
  const _Loader();
  @override
  Widget build(BuildContext context) => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                  strokeWidth: 1.5, color: AppTheme.textPrimary),
            ),
            SizedBox(height: 14),
            Text('Starting cameraâ€¦',
                style: TextStyle(
                    color: AppTheme.textSecondary, fontSize: 13)),
          ],
        ),
      );
}

class _PermissionDenied extends StatelessWidget {
  final VoidCallback onRetry;
  const _PermissionDenied({required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('ðŸ“·', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 20),
              const Text('Camera Access Required',
                  style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center),
              const SizedBox(height: 10),
              const Text(
                  'Grant camera permission to analyse your face condition.',
                  style: TextStyle(
                      color: AppTheme.textSecondary, fontSize: 14),
                  textAlign: TextAlign.center),
              const SizedBox(height: 28),
              ElevatedButton(
                  onPressed: onRetry,
                  child: const Text('Grant Permission')),
            ],
          ),
        ),
      );
}
