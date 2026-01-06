import 'package:equatable/equatable.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';

/// Statistics summary model
class StatisticsSummaryModel extends Equatable {
  final int totalTrips;
  final int totalDetections;
  final int totalDurationMinutes;
  final Map<String, dynamic> detectionBreakdown;
  final List<TripModel>? recentTrips;

  const StatisticsSummaryModel({
    required this.totalTrips,
    required this.totalDetections,
    required this.totalDurationMinutes,
    required this.detectionBreakdown,
    this.recentTrips,
  });

  factory StatisticsSummaryModel.fromJson(Map<String, dynamic> json) {
    return StatisticsSummaryModel(
      totalTrips: json['total_trips'] as int,
      totalDetections: json['total_detections'] as int,
      totalDurationMinutes: json['total_duration_minutes'] as int,
      detectionBreakdown: Map<String, dynamic>.from(
        json['detection_breakdown'] as Map<String, dynamic>,
      ),
      recentTrips: json['recent_trips'] != null
          ? (json['recent_trips'] as List)
              .map((trip) => TripModel.fromSummary(trip))
              .toList()
          : null,
    );
  }

  @override
  List<Object?> get props => [
        totalTrips,
        totalDetections,
        totalDurationMinutes,
        detectionBreakdown,
        recentTrips,
      ];
}

/// Duration statistics model
class DurationStatisticsModel extends Equatable {
  final double todayHours;
  final double weekHours;
  final double monthHours;
  final double yearHours;

  const DurationStatisticsModel({
    required this.todayHours,
    required this.weekHours,
    required this.monthHours,
    required this.yearHours,
  });

  factory DurationStatisticsModel.fromJson(Map<String, dynamic> json) {
    return DurationStatisticsModel(
      todayHours: (json['today_hours'] as num).toDouble(),
      weekHours: (json['week_hours'] as num).toDouble(),
      monthHours: (json['month_hours'] as num).toDouble(),
      yearHours: (json['year_hours'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [
        todayHours,
        weekHours,
        monthHours,
        yearHours,
      ];
}

/// Calendar statistics model
class CalendarStatisticsModel extends Equatable {
  final List<DateTime> activeDays;

  const CalendarStatisticsModel({
    required this.activeDays,
  });

  factory CalendarStatisticsModel.fromJson(Map<String, dynamic> json) {
    return CalendarStatisticsModel(
      activeDays: (json['active_days'] as List)
          .map((day) => DateTime.parse(day as String))
          .toList(),
    );
  }

  @override
  List<Object?> get props => [activeDays];
}
