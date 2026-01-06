import 'package:drowsiness_detection_app/data/services/api_service.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';

/// Trip and detection repository
class TripRepository {
  final ApiService _apiService;

  TripRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<TripModel> startTrip() async {
    return await _apiService.startTrip();
  }

  Future<TripModel> endTrip() async {
    return await _apiService.endTrip();
  }

  Future<DetectionLogModel> logDetection(DetectionRequest request) async {
    return await _apiService.logDetection(request);
  }

  Future<TripModel> getTripDetails(int tripId) async {
    return await _apiService.getTripDetails(tripId);
  }

  Future<List<TripModel>> getTrips({String? period, int limit = 10}) async {
    return await _apiService.getTrips(period: period, limit: limit);
  }
}
