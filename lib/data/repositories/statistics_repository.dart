import 'package:drowsiness_detection_app/data/services/api_service.dart';
import 'package:drowsiness_detection_app/data/models/statistics_model.dart';

/// Statistics repository
class StatisticsRepository {
  final ApiService _apiService;

  StatisticsRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<StatisticsSummaryModel> getSummary({String? period}) async {
    return await _apiService.getStatisticsSummary(period: period);
  }

  Future<DurationStatisticsModel> getDurations() async {
    return await _apiService.getDurationStatistics();
  }

  Future<CalendarStatisticsModel> getCalendar(int month, int year) async {
    return await _apiService.getCalendarStatistics(month, year);
  }
}
