import 'package:equatable/equatable.dart';

/// Splash screen state
abstract class SplashState extends Equatable {
  const SplashState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class SplashInitial extends SplashState {}

/// Checking permissions
class SplashCheckingPermissions extends SplashState {}

/// Permissions granted
class SplashPermissionsGranted extends SplashState {}

/// Permissions denied
class SplashPermissionsDenied extends SplashState {
  final String message;

  const SplashPermissionsDenied(this.message);

  @override
  List<Object?> get props => [message];
}

/// Checking authentication
class SplashCheckingAuth extends SplashState {}

/// Navigate to login
class SplashNavigateToLogin extends SplashState {}

/// Navigate to home
class SplashNavigateToHome extends SplashState {}

/// Error state
class SplashError extends SplashState {
  final String message;

  const SplashError(this.message);

  @override
  List<Object?> get props => [message];
}
