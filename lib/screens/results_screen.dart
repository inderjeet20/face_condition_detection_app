import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../models/face_analysis_result.dart';
import '../theme/app_theme.dart';

class ResultsScreen extends StatelessWidget {
  final CapturePayload payload;
  const ResultsScreen({super.key, required this.payload});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.background,
          elevation: 0,
          leadingWidth: 56,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
            onPressed: () => Get.back(),
            color: AppTheme.textPrimary,
          ),
          title: const Text('Analysis', style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w500, letterSpacing: -0.3)),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(0.5),
            child: Container(height: 0.5, color: AppTheme.border),
          ),
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Photo
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AspectRatio(
                  aspectRatio: 3 / 4,
                  child: Image.memory(payload.imageBytes, fit: BoxFit.cover),
                ),
              ),
            ),

            // Meta row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: _MetaRow(payload: payload),
            ),

            // Face cards or no-face
            if (!payload.hasFaces)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _NoFaceCard(),
              )
            else
              ...payload.results.asMap().entries.map((e) => Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: _FaceCard(result: e.value, index: e.key, total: payload.faceCount),
                  )),

            // Retake
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 40),
              child: OutlinedButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.camera_alt_rounded, size: 17),
                label: const Text('Retake'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: AppTheme.border, width: 0.5),
                  foregroundColor: AppTheme.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Meta Row ─────────────────────────────────────────────────────────────────

class _MetaRow extends StatelessWidget {
  final CapturePayload payload;
  const _MetaRow({required this.payload});

  @override
  Widget build(BuildContext context) {
    final ms = payload.processingMs.toInt();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _MetaTile(icon: '⏱', label: '${ms}ms'),
          Container(width: 0.5, height: 28, color: AppTheme.border),
          _MetaTile(icon: payload.lighting.icon, label: payload.lighting.label),
          Container(width: 0.5, height: 28, color: AppTheme.border),
          _MetaTile(icon: '👤', label: payload.hasFaces ? '${payload.faceCount} face${payload.faceCount == 1 ? "" : "s"}' : 'None'),
        ],
      ),
    );
  }
}

class _MetaTile extends StatelessWidget {
  final String icon;
  final String label;
  const _MetaTile({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(icon, style: const TextStyle(fontSize: 17)),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

// ─── Face Card ────────────────────────────────────────────────────────────────

class _FaceCard extends StatelessWidget {
  final FaceAnalysisResult result;
  final int index;
  final int total;
  const _FaceCard({required this.result, required this.index, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (total > 1)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border, width: 0.5))),
              child: Text('Face ', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.5)),
            ),

          // Emotion hero
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
            child: Row(
              children: [
                Text(result.emotion.emoji, style: const TextStyle(fontSize: 54)),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(result.emotion.label, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.8)),
                      const SizedBox(height: 3),
                      Text('% confidence', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Container(height: 0.5, color: AppTheme.border),

          // Metrics
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('METRICS', style: TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 1.2)),
                const SizedBox(height: 12),
                _Bar(label: 'Smile', value: result.smileProbability, emoji: '😊'),
                const SizedBox(height: 10),
                _Bar(label: 'Left eye open', value: result.leftEyeOpen, emoji: '👁'),
                const SizedBox(height: 10),
                _Bar(label: 'Right eye open', value: result.rightEyeOpen, emoji: '👁'),
              ],
            ),
          ),

          Container(height: 0.5, color: AppTheme.border),

          // Info tiles
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(child: _InfoTile(label: 'Yaw', value: '°')),
                const SizedBox(width: 10),
                Expanded(child: _InfoTile(label: 'Roll', value: '°')),
                const SizedBox(width: 10),
                Expanded(child: _InfoTile(label: 'Distance', value: result.distance.label)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final String label;
  final double value;
  final String emoji;
  const _Bar({required this.label, required this.value, required this.emoji});
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$emoji $label', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
            Text('${(value * 100).toStringAsFixed(0)}%', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: value.clamp(0.0, 1.0), backgroundColor: AppTheme.border, valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.textPrimary), minHeight: 4),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile({required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.border, width: 0.5)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 0.3)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

// ─── No Face Card ─────────────────────────────────────────────────────────────

class _NoFaceCard extends StatelessWidget {
  const _NoFaceCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppTheme.border, width: 0.5)),
      child: const Column(
        children: [
          Text('🤷', style: TextStyle(fontSize: 40)),
          SizedBox(height: 12),
          Text('No face detected', style: TextStyle(color: AppTheme.textPrimary, fontSize: 17, fontWeight: FontWeight.w600)),
          SizedBox(height: 8),
          Text('Ensure your face is well-lit and centred in the frame.', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
