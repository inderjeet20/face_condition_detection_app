import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:permission_handler/permission_handler.dart';

import '../models/face_analysis_result.dart';
import '../utils/emotion_analyzer.dart';
import '../utils/face_distance_estimator.dart';
import '../utils/image_converter.dart';
import '../utils/lighting_analyzer.dart';

class AppCameraController extends GetxController {
  final isInitialized = false.obs;
  final isPermissionDenied = false.obs;
  final isCapturing = false.obs;
  final detectedFaces = <LiveFaceData>[].obs;
  final lightingResult = Rx<LightingResult>(const LightingResult(
    label: 'Analyzing',
    icon: '...',
    brightness: 128,
    level: LightingLevel.good,
  ));
  final processingMs = 0.0.obs;
  final imageSize = const Size(640, 480).obs;

  CameraController? _camera;
  FaceDetector? _detector;
  bool _busy = false;
  int _frameCount = 0;
  CameraDescription? _desc;

  // Process every 3rd frame — big speed win on slow devices
  static const int _processEvery = 3;

  CameraController? get cameraController => _camera;
  CameraDescription? get cameraDescription => _desc;

  @override
  void onInit() { super.onInit(); _init(); }

  @override
  void onClose() { _dispose(); super.onClose(); }

  Future<void> _init() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) { isPermissionDenied.value = true; return; }

    final cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _desc = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );

    _detector = FaceDetector(
      options: FaceDetectorOptions(
        enableClassification: true,
        enableLandmarks: false,
        enableContours: false,
        enableTracking: true,
        minFaceSize: 0.15,
        performanceMode: FaceDetectorMode.fast,
      ),
    );

    _camera = CameraController(
      _desc!,
      ResolutionPreset.low,  // ← low = fastest frame processing
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );

    await _camera!.initialize();
    await _camera!.lockCaptureOrientation(DeviceOrientation.portraitUp);
    isInitialized.value = true;
    await _camera!.startImageStream(_onFrame);
  }

  void _onFrame(CameraImage frame) {
    _frameCount++;
    if (_busy || _frameCount % _processEvery != 0) return;
    _busy = true;
    _process(frame);
  }

  Future<void> _process(CameraImage frame) async {
    final t = DateTime.now();
    try {
      final inputImage = ImageConverter.convert(frame, _desc!);
      if (inputImage == null) return;

      final faces = await _detector!.processImage(inputImage);
      final imgSize = Size(frame.width.toDouble(), frame.height.toDouble());

      detectedFaces.value = faces.map((f) => LiveFaceData(
            face: f,
            emotion: EmotionAnalyzer.analyze(f),
            distance: FaceDistanceEstimator.estimate(f.boundingBox, imgSize),
          )).toList();

      imageSize.value = imgSize;
      processingMs.value = DateTime.now().difference(t).inMilliseconds.toDouble();

      // Lighting is cheap but no need every frame — every 15 processed frames
      if (_frameCount % (_processEvery * 15) == 0) {
        lightingResult.value = LightingAnalyzer.analyze(frame);
      }
    } catch (_) {
    } finally {
      _busy = false;
    }
  }

  Future<CapturePayload?> captureAndAnalyze() async {
    if (isCapturing.value || _camera == null) return null;
    isCapturing.value = true;
    try {
      await _camera!.stopImageStream();
      final file = await _camera!.takePicture();
      final bytes = await file.readAsBytes();

      final t = DateTime.now();
      final faces = await _detector!.processImage(InputImage.fromFilePath(file.path));
      final ms = DateTime.now().difference(t).inMilliseconds.toDouble();

      final results = faces.map((f) => FaceAnalysisResult(
            face: f,
            emotion: EmotionAnalyzer.analyze(f),
            distance: FaceDistanceEstimator.estimate(f.boundingBox, imageSize.value),
            lighting: lightingResult.value,
            processingMs: ms,
          )).toList();

      return CapturePayload(
        imageBytes: bytes,
        results: results,
        lighting: lightingResult.value,
        processingMs: ms,
      );
    } catch (_) {
      return null;
    } finally {
      await Future.delayed(const Duration(milliseconds: 200));
      try { await _camera!.startImageStream(_onFrame); } catch (_) {}
      isCapturing.value = false;
    }
  }

  Future<void> retryPermission() async {
    isPermissionDenied.value = false;
    await _init();
  }

  void _dispose() {
    try { _camera?.stopImageStream(); } catch (_) {}
    _camera?.dispose();
    _detector?.close();
  }
}
