import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:drowsiness_detection_app/core/utils/permission_helper.dart';
import 'package:drowsiness_detection_app/data/repositories/auth_repository.dart';
import 'package:drowsiness_detection_app/features/splash/splash_state.dart';

/// Splash screen cubit
class SplashCubit extends Cubit<SplashState> {
  final AuthRepository _authRepository;

  SplashCubit({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository(),
        super(SplashInitial());

  /// Initialize app
  Future<void> initialize() async {
    try {
      // Check permissions first
      emit(SplashCheckingPermissions());
      await Future.delayed(const Duration(seconds: 1)); // Show splash for a moment

      final permissionsGranted = await PermissionHelper.areAllPermissionsGranted();
      
      if (!permissionsGranted) {
        // Request permissions
        final permissions = await PermissionHelper.requestAllPermissions();
        final allGranted = permissions.values.every((granted) => granted);
        
        if (!allGranted) {
          emit(const SplashPermissionsDenied(
            'Camera and microphone permissions are required for this app to work.',
          ));
          return;
        }
      }

      emit(SplashPermissionsGranted());
      
      // Check authentication
      emit(SplashCheckingAuth());
      await Future.delayed(const Duration(milliseconds: 500));

      final isLoggedIn = await _authRepository.isLoggedIn();
      
      if (isLoggedIn) {
        emit(SplashNavigateToHome());
      } else {
        emit(SplashNavigateToLogin());
      }
    } catch (e) {
      emit(SplashError(e.toString()));
    }
  }

  /// Retry after permission denial
  Future<void> retry() async {
    await initialize();
  }

  /// Open app settings
  Future<void> openSettings() async {
    await PermissionHelper.openAppSettings();
  }
}
