import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drowsiness_detection_app/data/repositories/auth_repository.dart';
import 'package:drowsiness_detection_app/features/auth/login_state.dart';

/// Login cubit
class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(LoginInitial());

  /// Login with email and password
  Future<void> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      emit(const LoginError('Vui lòng nhập email và mật khẩu'));
      return;
    }

    if (!_isValidEmail(email)) {
      emit(const LoginError('Email không hợp lệ'));
      return;
    }

    emit(LoginLoading());

    try {
      await _authRepository.login(email, password);
      final user = await _authRepository.getCurrentUser();
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginError(_getErrorMessage(e)));
    }
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Get user-friendly error message
  String _getErrorMessage(dynamic error) {
    final errorString = error.toString();
    if (errorString.contains('401') || errorString.contains('Unauthorized')) {
      return 'Email hoặc mật khẩu không đúng';
    } else if (errorString.contains('timeout') || errorString.contains('network')) {
      return 'Lỗi kết nối mạng. Vui lòng thử lại.';
    }
    return 'Đã xảy ra lỗi. Vui lòng thử lại.';
  }

  /// Reset state
  void reset() {
    emit(LoginInitial());
  }
}
