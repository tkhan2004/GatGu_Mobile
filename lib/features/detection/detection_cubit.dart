import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import 'package:drowsiness_detection_app/data/services/camera_service.dart';
import 'package:drowsiness_detection_app/data/repositories/trip_repository.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';
import 'package:drowsiness_detection_app/data/models/detection_result.dart';
import 'package:drowsiness_detection_app/core/services/onnx_service.dart';
import 'package:drowsiness_detection_app/core/services/detection_post_processor.dart';
import 'package:drowsiness_detection_app/core/utils/sound_helper.dart';
import 'package:drowsiness_detection_app/core/utils/vibration_helper.dart';
import 'package:drowsiness_detection_app/features/detection/detection_state.dart';

/// Detection cubit with ONNX model integration
class DetectionCubit extends Cubit<DetectionState> {
  final CameraService _cameraService;
  final TripRepository _tripRepository;
  final OnnxService _onnxService;
  final DetectionPostProcessor _postProcessor;
  
  Timer? _detectionTimer;
  TripModel? _currentTrip;
  int _detectionCount = 0;
  List<DetectionResult> _currentDetections = [];

  DetectionCubit({
    CameraService? cameraService,
    TripRepository? tripRepository,
    OnnxService? onnxService,
    DetectionPostProcessor? postProcessor,
  })  : _cameraService = cameraService ?? CameraService(),
        _tripRepository = tripRepository ?? TripRepository(),
        _onnxService = onnxService ?? OnnxService(),
        _postProcessor = postProcessor ?? DetectionPostProcessor(),
        super(DetectionInitial());

  CameraService get cameraService => _cameraService;
  List<DetectionResult> get currentDetections => _currentDetections;

  /// Initialize camera and load ONNX model
  Future<void> initializeCamera() async {
    emit(DetectionInitializingCamera());

    try {
      // Initialize camera
      await _cameraService.initialize(useFrontCamera: true);
      
      // Load ONNX model
      await _onnxService.loadModel();
      
      emit(DetectionCameraReady());
    } catch (e) {
      emit(DetectionCameraError(e.toString()));
    }
  }

  /// Start detection with ONNX inference
  Future<void> startDetection() async {
    try {
      // Start trip
      _currentTrip = await _tripRepository.startTrip();
      _detectionCount = 0;
      _currentDetections = [];

      emit(DetectionDetecting(
        trip: _currentTrip!,
        status: 'awake',
        confidence: 0.0,
        detectionCount: 0,
      ));

      // Start periodic detection (every 1 second for real-time feel)
      _detectionTimer = Timer.periodic(
        const Duration(milliseconds: 1000),
        (_) => _performOnnxDetection(),
      );
    } catch (e) {
      emit(DetectionError(e.toString()));
    }
  }

  /// Perform ONNX detection on current camera frame
  Future<void> _performOnnxDetection() async {
    if (state is! DetectionDetecting) return;
    
    // Try ONNX inference if initialized
    if (_onnxService.isInitialized) {
      try {
        // Start camera image stream if not already started
        final controller = _cameraService.controller;
        if (controller != null && !controller.value.isStreamingImages) {
          await controller.startImageStream((CameraImage image) async {
            // Process frame through ONNX
            await _processCameraImage(image);
          });
          return; // Stream started, exit
        }
      } catch (e) {
        print('ONNX detection error: $e');
        // Fall through to mock detection
      }
    }
    
    // Fallback to mock detection if ONNX not available
    await _performMockDetection();
  }

  /// Process camera image through ONNX pipeline
  int _frameCount = 0;
  bool _isProcessing = false;

  Future<void> _processCameraImage(CameraImage cameraImage) async {
    // Skip frames if already processing or not every 3rd frame
    _frameCount++;
    if (_isProcessing || _frameCount % 3 != 0) return;
    
    _isProcessing = true;
    
    try {
      // Preprocess image
      final inputData = _onnxService.preprocessImage(cameraImage);

      // Run inference
      final rawOutput = await _onnxService.runInference(inputData);

      // Post-process output
      final allDetections = _postProcessor.getAllDetections(rawOutput);
      final primaryDetection = _postProcessor.getMostSevereDetection(allDetections);

      // Update current detections for visualization
      _currentDetections = allDetections;

      if (primaryDetection != null) {
        final status = primaryDetection.className;
        final confidence = primaryDetection.confidence;

        // Log detection if not awake
        if (status != 'awake') {
          await _tripRepository.logDetection(
            DetectionRequest(
              eventType: status,
              confidence: confidence,
            ),
          );
          _detectionCount++;

          // Trigger alerts
          _triggerAlerts(status);
        }

        // Update state
        if (state is DetectionDetecting) {
          final currentState = state as DetectionDetecting;
          emit(currentState.copyWith(
            status: status,
            confidence: confidence,
            detectionCount: _detectionCount,
          ));
        }
      }
    } catch (e) {
      print('Error processing camera image: $e');
    } finally {
      _isProcessing = false;
    }
  }

  /// Mock detection (fallback when ONNX not available)
  Future<void> _performMockDetection() async {
    if (state is! DetectionDetecting) return;

    try {
      final mockStatus = _getMockStatus();
      final mockConfidence = _getMockConfidence();

      // Log detection if not awake
      if (mockStatus != 'awake') {
        await _tripRepository.logDetection(
          DetectionRequest(
            eventType: mockStatus,
            confidence: mockConfidence,
          ),
        );
        _detectionCount++;

        // Trigger alerts
        _triggerAlerts(mockStatus);
      }

      final currentState = state as DetectionDetecting;
      emit(currentState.copyWith(
        status: mockStatus,
        confidence: mockConfidence,
        detectionCount: _detectionCount,
      ));
    } catch (e) {
      print('Mock detection error: $e');
    }
  }

  /// Mock status generator (for testing)
  String _getMockStatus() {
    final random = DateTime.now().millisecond % 100;
    if (random < 70) return 'awake';
    if (random < 85) return 'distracted';
    if (random < 95) return 'yawn';
    return 'drowsy';
  }

  /// Mock confidence generator
  double _getMockConfidence() {
    return 0.7 + (DateTime.now().millisecond % 30) / 100;
  }

  /// Trigger alerts based on status
  void _triggerAlerts(String status) {
    if (status == 'drowsy' || status == 'head drop') {
      SoundHelper.playAlertSound();
      VibrationHelper.vibratePattern();
    } else if (status == 'distracted' || status == 'phone' || status == 'yawn') {
      SoundHelper.playWarningSound();
      VibrationHelper.vibrateShort();
    }
  }

  /// Stop detection
  Future<void> stopDetection() async {
    _detectionTimer?.cancel();
    _detectionTimer = null;

    // Stop camera image stream
    try {
      final controller = _cameraService.controller;
      if (controller != null && controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (e) {
      print('Error stopping image stream: $e');
    }

    try {
      if (_currentTrip != null) {
        final endedTrip = await _tripRepository.endTrip();
        emit(DetectionTripEnded(endedTrip));
        _currentTrip = null;
        _detectionCount = 0;
        _currentDetections = [];
      }
    } catch (e) {
      emit(DetectionError(e.toString()));
    }
  }

  /// Switch camera
  Future<void> switchCamera() async {
    try {
      await _cameraService.switchCamera();
    } catch (e) {
      emit(DetectionCameraError(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _detectionTimer?.cancel();
    _cameraService.dispose();
    _onnxService.dispose();
    return super.close();
  }
}
