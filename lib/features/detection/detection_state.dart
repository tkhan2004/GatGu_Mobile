import 'package:equatable/equatable.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';

/// Detection state
abstract class DetectionState extends Equatable {
  const DetectionState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class DetectionInitial extends DetectionState {}

/// Initializing camera
class DetectionInitializingCamera extends DetectionState {}

/// Camera ready
class DetectionCameraReady extends DetectionState {}

/// Camera error
class DetectionCameraError extends DetectionState {
  final String message;

  const DetectionCameraError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Detecting state
class DetectionDetecting extends DetectionState {
  final TripModel trip;
  final String status; // awake, distracted, drowsy
  final double confidence;
  final int detectionCount;

  const DetectionDetecting({
    required this.trip,
    required this.status,
    required this.confidence,
    required this.detectionCount,
  });

  @override
  List<Object?> get props => [trip, status, confidence, detectionCount];

  DetectionDetecting copyWith({
    TripModel? trip,
    String? status,
    double? confidence,
    int? detectionCount,
  }) {
    return DetectionDetecting(
      trip: trip ?? this.trip,
      status: status ?? this.status,
      confidence: confidence ?? this.confidence,
      detectionCount: detectionCount ?? this.detectionCount,
    );
  }
}

/// Trip ended
class DetectionTripEnded extends DetectionState {
  final TripModel trip;

  const DetectionTripEnded(this.trip);

  @override
  List<Object?> get props => [trip];
}

/// Error state
class DetectionError extends DetectionState {
  final String message;

  const DetectionError(this.message);

  @override
  List<Object?> get props => [message];
}
