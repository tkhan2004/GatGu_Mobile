import 'package:equatable/equatable.dart';

/// Trip model
class TripModel extends Equatable {
  final int tripId;
  final int userId;
  final DateTime startTime;
  final DateTime? endTime;
  final String status; // ONGOING, FINISHED
  final List<DetectionLogModel>? logs;
  final int? totalDetections;
  final int? durationMinutes;

  const TripModel({
    required this.tripId,
    required this.userId,
    required this.startTime,
    this.endTime,
    required this.status,
    this.logs,
    this.totalDetections,
    this.durationMinutes,
  });

  /// Factory for full trip with logs (from /statistics/trips/{id})
  factory TripModel.fromJson(Map<String, dynamic> json) {
    return TripModel(
      tripId: json['trip_id'] as int,
      userId: json['user_id'] as int,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
      status: json['status'] as String,
      logs: json['logs'] != null
          ? (json['logs'] as List)
              .map((log) => DetectionLogModel.fromJson(log))
              .toList()
          : null,
      totalDetections: json['total_detections'] as int? ?? 0,
      durationMinutes: json['duration_minutes'] as int?,
    );
  }

  /// Factory for trip summary (from /statistics/trips list)
  factory TripModel.fromSummary(Map<String, dynamic> json) {
    return TripModel(
      tripId: json['trip_id'] as int,
      userId: json['user_id'] as int,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: json['end_time'] != null
          ? DateTime.parse(json['end_time'] as String)
          : null,
      status: json['status'] as String,
      logs: null, // TripSummary doesn't include logs
      totalDetections: json['total_detections'] as int? ?? 0,
      durationMinutes: json['duration_minutes'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'trip_id': tripId,
      'user_id': userId,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'status': status,
      'logs': logs?.map((log) => log.toJson()).toList(),
      'total_detections': totalDetections,
      'duration_minutes': durationMinutes,
    };
  }

  @override
  List<Object?> get props => [
        tripId,
        userId,
        startTime,
        endTime,
        status,
        logs,
        totalDetections,
        durationMinutes,
      ];
}

/// Detection log model
class DetectionLogModel extends Equatable {
  final int logId;
  final int tripId;
  final String eventType; // drowsy, distracted, yawn, phone
  final double confidence;
  final DateTime timestamp;
  final String? gpsLocation;

  const DetectionLogModel({
    required this.logId,
    required this.tripId,
    required this.eventType,
    required this.confidence,
    required this.timestamp,
    this.gpsLocation,
  });

  factory DetectionLogModel.fromJson(Map<String, dynamic> json) {
    return DetectionLogModel(
      logId: json['log_id'] as int,
      tripId: json['trip_id'] as int,
      eventType: json['event_type'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      gpsLocation: json['gps_location'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'log_id': logId,
      'trip_id': tripId,
      'event_type': eventType,
      'confidence': confidence,
      'timestamp': timestamp.toIso8601String(),
      'gps_location': gpsLocation,
    };
  }

  @override
  List<Object?> get props => [
        logId,
        tripId,
        eventType,
        confidence,
        timestamp,
        gpsLocation,
      ];
}

/// Detection request model
class DetectionRequest {
  final String eventType;
  final double confidence;
  final String? gpsLocation;

  const DetectionRequest({
    required this.eventType,
    required this.confidence,
    this.gpsLocation,
  });

  Map<String, dynamic> toJson() {
    return {
      'event_type': eventType,
      'confidence': confidence,
      if (gpsLocation != null) 'gps_location': gpsLocation,
    };
  }
}
