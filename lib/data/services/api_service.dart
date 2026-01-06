import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:drowsiness_detection_app/core/config/api_config.dart';
import 'package:drowsiness_detection_app/data/models/auth_model.dart';
import 'package:drowsiness_detection_app/data/models/user_model.dart';
import 'package:drowsiness_detection_app/data/models/trip_model.dart';
import 'package:drowsiness_detection_app/data/models/contact_model.dart';
import 'package:drowsiness_detection_app/data/models/statistics_model.dart';

/// API Service for all backend communication
class ApiService {
  static const String _tokenKey = 'auth_token';
  
  final Dio _dio;
  final FlutterSecureStorage _storage;

  ApiService({
    Dio? dio,
    FlutterSecureStorage? storage,
  })  : _dio = dio ?? Dio(),
        _storage = storage ?? const FlutterSecureStorage() {
    _dio.options.baseUrl = ApiConfig.baseUrl;
    _dio.options.connectTimeout = ApiConfig.connectTimeout;
    _dio.options.receiveTimeout = ApiConfig.receiveTimeout;
    
    // Add interceptor for authentication
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (error, handler) {
          // TODO: Handle 401 errors (token expired)
          return handler.next(error);
        },
      ),
    );
  }

  // ==================== Token Management ====================

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  // ==================== Authentication ====================

  Future<UserModel> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        '/users/register',
        data: request.toJson(),
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<AuthTokenModel> login(String email, String password) async {
    try {
      final response = await _dio.post(
        '/users/token',
        data: {
          'username': email, // API uses 'username' field for email
          'password': password,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
        ),
      );
      final token = AuthTokenModel.fromJson(response.data);
      await saveToken(token.accessToken);
      return token;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> getCurrentUser() async {
    try {
      final response = await _dio.get('/users/me');
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel> updateUser(UserUpdateRequest request) async {
    try {
      final response = await _dio.put(
        '/users/me',
        data: request.toJson(),
      );
      return UserModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> forgotPassword(ForgotPasswordRequest request) async {
    try {
      final response = await _dio.post(
        '/users/forgot-password',
        data: request.toJson(),
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> resetPassword(ResetPasswordRequest request) async {
    try {
      final response = await _dio.post(
        '/users/reset-password',
        data: request.toJson(),
      );
      return response.data;
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== Trips ====================

  Future<TripModel> startTrip() async {
    try {
      final response = await _dio.post('/trips/start');
      return TripModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<TripModel> endTrip() async {
    try {
      final response = await _dio.post('/trips/end');
      return TripModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<DetectionLogModel> logDetection(DetectionRequest request) async {
    try {
      final response = await _dio.post(
        '/trips/detections',
        data: request.toJson(),
      );
      return DetectionLogModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<TripModel> getTripDetails(int tripId) async {
    try {
      final response = await _dio.get('/statistics/trips/$tripId');
      return TripModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== Contacts ====================

  Future<List<ContactModel>> getContacts() async {
    try {
      final response = await _dio.get('/contacts/');
      return (response.data as List)
          .map((contact) => ContactModel.fromJson(contact))
          .toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<ContactModel> createContact(ContactRequest request) async {
    try {
      final response = await _dio.post(
        '/contacts/',
        data: request.toJson(),
      );
      return ContactModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<ContactModel> updateContact(int contactId, ContactRequest request) async {
    try {
      final response = await _dio.put(
        '/contacts/$contactId',
        data: request.toJson(),
      );
      return ContactModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteContact(int contactId) async {
    try {
      await _dio.delete('/contacts/$contactId');
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== Statistics ====================

  Future<StatisticsSummaryModel> getStatisticsSummary({String? period}) async {
    try {
      final response = await _dio.get(
        '/statistics/summary',
        queryParameters: period != null ? {'period': period} : null,
      );
      return StatisticsSummaryModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<DurationStatisticsModel> getDurationStatistics() async {
    try {
      final response = await _dio.get('/statistics/durations');
      return DurationStatisticsModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<CalendarStatisticsModel> getCalendarStatistics(int month, int year) async {
    try {
      final response = await _dio.get(
        '/statistics/calendar',
        queryParameters: {'month': month, 'year': year},
      );
      return CalendarStatisticsModel.fromJson(response.data);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<TripModel>> getTrips({String? period, int limit = 10}) async {
    try {
      final response = await _dio.get(
        '/statistics/trips',
        queryParameters: {
          'limit': limit,
          if (period != null) 'period': period,
        },
      );
      return (response.data as List)
          .map((trip) => TripModel.fromSummary(trip))
          .toList();
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ==================== Error Handling ====================

  Exception _handleError(dynamic error) {
    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return Exception('Connection timeout. Please check your internet connection.');
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          final message = error.response?.data?['detail'] ?? 
                         error.response?.data?['message'] ?? 
                         'An error occurred';
          return Exception('Error $statusCode: $message');
        case DioExceptionType.cancel:
          return Exception('Request cancelled');
        default:
          return Exception('Network error. Please try again.');
      }
    }
    return Exception('An unexpected error occurred');
  }
}
