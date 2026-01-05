import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:drowsiness_detection_app/core/constants/app_colors.dart';
import 'package:drowsiness_detection_app/core/constants/app_strings.dart';
import 'package:drowsiness_detection_app/core/widgets/primary_button.dart';
import 'package:drowsiness_detection_app/features/splash/splash_cubit.dart';
import 'package:drowsiness_detection_app/features/splash/splash_state.dart';

/// Splash screen
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashCubit()..initialize(),
      child: const SplashView(),
    );
  }
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<SplashCubit, SplashState>(
        listener: (context, state) {
          if (state is SplashNavigateToLogin) {
            context.go('/login');
          } else if (state is SplashNavigateToHome) {
            context.go('/home');
          }
        },
        builder: (context, state) {
          return Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: SafeArea(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // App Logo
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: AppColors.backgroundWhite,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryBlue.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.remove_red_eye,
                          size: 60,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // App Name
                      Text(
                        AppStrings.appName,
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              color: AppColors.textWhite,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 48),
                      
                      // Status Message
                      if (state is SplashCheckingPermissions)
                        const _StatusMessage(message: 'Đang kiểm tra quyền truy cập...')
                      else if (state is SplashCheckingAuth)
                        const _StatusMessage(message: 'Đang kiểm tra đăng nhập...')
                      else if (state is SplashPermissionsDenied)
                        _PermissionDeniedView(message: state.message)
                      else if (state is SplashError)
                        _ErrorView(message: state.message)
                      else
                        const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.textWhite,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusMessage extends StatelessWidget {
  final String message;

  const _StatusMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.textWhite),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textWhite,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  final String message;

  const _PermissionDeniedView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.warning_amber_rounded,
          size: 64,
          color: AppColors.statusDistracted,
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textWhite,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: 'Mở cài đặt',
          onPressed: () {
            context.read<SplashCubit>().openSettings();
          },
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            context.read<SplashCubit>().retry();
          },
          child: const Text(
            'Thử lại',
            style: TextStyle(color: AppColors.textWhite),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;

  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(
          Icons.error_outline,
          size: 64,
          color: AppColors.accentRed,
        ),
        const SizedBox(height: 16),
        Text(
          message,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.textWhite,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: AppStrings.retry,
          onPressed: () {
            context.read<SplashCubit>().retry();
          },
        ),
      ],
    );
  }
}
