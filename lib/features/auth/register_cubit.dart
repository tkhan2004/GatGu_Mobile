import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drowsiness_detection_app/data/repositories/auth_repository.dart';
import 'package:drowsiness_detection_app/data/models/auth_model.dart';
import 'package:drowsiness_detection_app/features/auth/register_state.dart';

/// Register cubit
class RegisterCubit extends Cubit<RegisterState> {
  final AuthRepository _authRepository;

  RegisterCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(RegisterInitial());

  /// Register new user
  Future<void> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String fullName,
    required String phoneNumber,
  }) async {
    // Validation
    if (email.isEmpty || password.isEmpty || fullName.isEmpty || phoneNumber.isEmpty) {
      emit(const RegisterError('Vui lòng điền đầy đủ thông tin'));
      return;
    }

    if (!_isValidEmail(email)) {
      emit(const RegisterError('Email không hợp lệ'));
      return;
    }

    if (password.length < 6) {
      emit(const RegisterError('Mật khẩu phải có ít nhất 6 ký tự'));
      return;
    }

    if (password != confirmPassword) {
      emit(const RegisterError('Mật khẩu xác nhận không khớp'));
      return;
    }

    if (!_isValidPhone(phoneNumber)) {
      emit(const RegisterError('Số điện thoại không hợp lệ'));
      return;
    }

    emit(RegisterLoading());

    try {
      final request = RegisterRequest(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
      );

      final user = await _authRepository.register(request);
      
      // Auto login after registration
      await _authRepository.login(email, password);
      
      emit(RegisterSuccess(user));
    } catch (e) {
      emit(RegisterError(_getErrorMessage(e)));
    }
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validate phone number
  bool _isValidPhone(String phone) {
    return RegExp(r'^[0-9]{10,11}$').hasMatch(phone);
  }

  /// Get user-friendly error message
  String _getErrorMessage(dynamic error) {
    final errorString = error.toString();
    if (errorString.contains('409') || errorString.contains('already exists')) {
      return 'Email đã được sử dụng';
    } else if (errorString.contains('timeout') || errorString.contains('network')) {
      return 'Lỗi kết nối mạng. Vui lòng thử lại.';
    }
    return 'Đã xảy ra lỗi. Vui lòng thử lại.';
  }

  /// Reset state
  void reset() {
    emit(RegisterInitial());
  }
}
