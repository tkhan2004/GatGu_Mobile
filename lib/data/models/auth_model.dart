import 'package:equatable/equatable.dart';

/// Authentication token model
class AuthTokenModel extends Equatable {
  final String accessToken;
  final String tokenType;

  const AuthTokenModel({
    required this.accessToken,
    required this.tokenType,
  });

  factory AuthTokenModel.fromJson(Map<String, dynamic> json) {
    return AuthTokenModel(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'token_type': tokenType,
    };
  }

  @override
  List<Object?> get props => [accessToken, tokenType];
}

/// Register request model
class RegisterRequest {
  final String email;
  final String password;
  final String fullName;
  final String phoneNumber;
  final String? avatarUrl;

  const RegisterRequest({
    required this.email,
    required this.password,
    required this.fullName,
    required this.phoneNumber,
    this.avatarUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'full_name': fullName,
      'phone_number': phoneNumber,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
    };
  }
}

/// Forgot password request model
class ForgotPasswordRequest {
  final String email;

  const ForgotPasswordRequest({required this.email});

  Map<String, dynamic> toJson() {
    return {'email': email};
  }
}

/// Reset password request model
class ResetPasswordRequest {
  final String email;
  final String newPassword;
  final String code;

  const ResetPasswordRequest({
    required this.email,
    required this.newPassword,
    required this.code,
  });

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'new_password': newPassword,
      'code': code,
    };
  }
}
