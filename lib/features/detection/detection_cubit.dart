import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drowsiness_detection_app/data/services/camera_service.dart';
import 'package:drowsiness_detection_app/data/repositories/trip_repository.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';
import 'package:drowsiness_detection_app/core/utils/sound_helper.dart';
import 'package:drowsiness_detection_app/core/utils/vibration_helper.dart';
import 'package:drowsiness_detection_app/features/detection/detection_state.dart';

/// Detection cubit
class DetectionCubit extends Cubit<DetectionState> {
  final CameraService _cameraService;
  final TripRepository _tripRepository;
  Timer? _detectionTimer;
  TripModel? _currentTrip;
  int _detectionCount = 0;

  DetectionCubit({
    CameraService? cameraService,
    TripRepository? tripRepository,
  })  : _cameraService = cameraService ?? CameraService(),
        _tripRepository = tripRepository ?? TripRepository(),
        super(DetectionInitial());

  CameraService get cameraService => _cameraService;

  /// Initialize camera
  Future<void> initializeCamera() async {
    emit(DetectionInitializingCamera());

    try {
      await _cameraService.initialize(useFrontCamera: true);
      emit(DetectionCameraReady());
    } catch (e) {
      emit(DetectionCameraError(e.toString()));
    }
  }

  /// Start detection
  Future<void> startDetection() async {
    try {
      // Start trip
      _currentTrip = await _tripRepository.startTrip();
      _detectionCount = 0;

      emit(DetectionDetecting(
        trip: _currentTrip!,
        status: 'awake',
        confidence: 0.0,
        detectionCount: 0,
      ));

      // Start periodic detection (every 2 seconds)
      _detectionTimer = Timer.periodic(
        const Duration(seconds: 2),
        (_) => _performDetection(),
      );
    } catch (e) {
      emit(DetectionError(e.toString()));
    }
  }

  /// Perform detection (mock for now)
  Future<void> _performDetection() async {
    if (state is! DetectionDetecting) return;

    try {
      // TODO: Implement actual detection by sending frame to backend
      // For now, use mock detection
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
      // Don't emit error, just log it
      print('Detection error: $e');
    }
  }

  /// Mock status generator (for testing without backend)
  String _getMockStatus() {
    final random = DateTime.now().millisecond % 100;
    if (random < 70) return 'awake';
    if (random < 90) return 'distracted';
    return 'drowsy';
  }

  /// Mock confidence generator
  double _getMockConfidence() {
    return 0.7 + (DateTime.now().millisecond % 30) / 100;
  }

  /// Trigger alerts based on status
  void _triggerAlerts(String status) {
    if (status == 'drowsy') {
      SoundHelper.playAlertSound();
      VibrationHelper.vibratePattern();
    } else if (status == 'distracted') {
      SoundHelper.playWarningSound();
      VibrationHelper.vibrateShort();
    }
  }

  /// Stop detection
  Future<void> stopDetection() async {
    _detectionTimer?.cancel();
    _detectionTimer = null;

    try {
      if (_currentTrip != null) {
        final endedTrip = await _tripRepository.endTrip();
        emit(DetectionTripEnded(endedTrip));
        _currentTrip = null;
        _detectionCount = 0;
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
    return super.close();
  }
}
