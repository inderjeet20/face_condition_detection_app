import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/camera_controller.dart';
import '../models/face_analysis_result.dart';
import '../theme/app_theme.dart';

/// Transparent stats strip shown at the top of the camera screen.
/// Displays: FPS / Processing time, Face count, Lighting, Distance.
class StatsBar extends StatelessWidget {
  const StatsBar({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<AppCameraController>();

    return SafeArea(
      bottom: false,
      child: Obx(() {
        final ms = ctrl.processingMs.value.toInt();
        final faceCount = ctrl.detectedFaces.length;
        final lighting = ctrl.lightingResult.value;
        final firstFace = faceCount > 0 ? ctrl.detectedFaces.first : null;
        final distance = firstFace?.distance;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.overlayDark,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.border.withValues(alpha: 0.5), width: 0.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Processing time + FPS
              _Chip(
                icon: '⚡',
                label: ms > 0 ? '${ms}ms' : '—',
              ),

              _Divider(),

              // Faces detected
              _Chip(
                icon: '👤',
                label: faceCount == 0
                    ? 'No face'
                    : faceCount == 1
                        ? '1 face'
                        : '$faceCount faces',
              ),

              _Divider(),

              // Lighting
              _Chip(
                icon: lighting.icon,
                label: lighting.label,
              ),

              // Distance (only when a face is present)
              if (distance != null) ...[
                _Divider(),
                _Chip(
                  icon: distance.icon,
                  label: distance.label,
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}

class _Chip extends StatelessWidget {
  final String icon;
  final String label;

  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 13)),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 11,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.1,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 0.5,
      height: 14,
      color: AppTheme.border,
    );
  }
}
