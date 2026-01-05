import 'package:drowsiness_detection_app/data/services/api_service.dart';
import 'package:drowsiness_detection_app/data/models/auth_model.dart';
import 'package:drowsiness_detection_app/data/models/user_model.dart';

/// Authentication repository
class AuthRepository {
  final ApiService _apiService;

  AuthRepository({ApiService? apiService})
      : _apiService = apiService ?? ApiService();

  Future<UserModel> register(RegisterRequest request) async {
    return await _apiService.register(request);
  }

  Future<AuthTokenModel> login(String email, String password) async {
    return await _apiService.login(email, password);
  }

  Future<UserModel> getCurrentUser() async {
    return await _apiService.getCurrentUser();
  }

  Future<UserModel> updateUser(UserUpdateRequest request) async {
    return await _apiService.updateUser(request);
  }

  Future<void> forgotPassword(String email) async {
    await _apiService.forgotPassword(ForgotPasswordRequest(email: email));
  }

  Future<void> resetPassword(String email, String newPassword, String code) async {
    await _apiService.resetPassword(
      ResetPasswordRequest(email: email, newPassword: newPassword, code: code),
    );
  }

  Future<void> logout() async {
    await _apiService.deleteToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await _apiService.getToken();
    return token != null;
  }
}
