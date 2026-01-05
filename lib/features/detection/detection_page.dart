import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:drowsiness_detection_app/core/constants/app_colors.dart';
import 'package:drowsiness_detection_app/core/constants/app_strings.dart';
import 'package:drowsiness_detection_app/core/widgets/primary_button.dart';
import 'package:drowsiness_detection_app/core/widgets/status_badge.dart';
import 'package:drowsiness_detection_app/core/widgets/camera_preview_widget.dart';
import 'package:drowsiness_detection_app/features/detection/detection_cubit.dart';
import 'package:drowsiness_detection_app/features/detection/detection_state.dart';

/// Detection page - Main detection screen
class DetectionPage extends StatelessWidget {
  const DetectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DetectionCubit()..initializeCamera(),
      child: const DetectionView(),
    );
  }
}

class DetectionView extends StatelessWidget {
  const DetectionView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.detection),
        actions: [
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            onPressed: () {
              context.read<DetectionCubit>().switchCamera();
            },
          ),
        ],
      ),
      body: BlocConsumer<DetectionCubit, DetectionState>(
        listener: (context, state) {
          if (state is DetectionTripEnded) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) => AlertDialog(
                title: const Text('Chuyến đi kết thúc'),
                content: Text(
                  'Thời gian: ${state.trip.durationMinutes ?? 0} phút\n'
                  'Số lần phát hiện: ${state.trip.totalDetections ?? 0}',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      context.pop(); // Close dialog
                      context.pop(); // Go back to home
                    },
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          } else if (state is DetectionError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.accentRed,
              ),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Camera Preview
                  Expanded(
                    flex: 3,
                    child: _buildCameraPreview(context, state),
                  ),
                  const SizedBox(height: 16),

                  // Status Badge
                  if (state is DetectionDetecting)
                    Center(
                      child: StatusBadge(
                        status: state.status,
                        confidence: state.confidence,
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Detection Stats
                  if (state is DetectionDetecting)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _StatItem(
                              icon: Icons.access_time,
                              label: 'Thời gian',
                              value: _formatDuration(state.trip.startTime),
                            ),
                            _StatItem(
                              icon: Icons.warning,
                              label: 'Phát hiện',
                              value: '${state.detectionCount}',
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),

                  // Control Buttons
                  _buildControlButtons(context, state),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCameraPreview(BuildContext context, DetectionState state) {
    if (state is DetectionInitializingCamera) {
      return const Center(child: CircularProgressIndicator());
    } else if (state is DetectionCameraError) {
      return CameraPreviewWidget(errorMessage: state.message);
    } else if (state is DetectionCameraReady || state is DetectionDetecting) {
      final cubit = context.read<DetectionCubit>();
      return CameraPreviewWidget(controller: cubit.cameraService.controller);
    }
    return const Center(child: CircularProgressIndicator());
  }

  Widget _buildControlButtons(BuildContext context, DetectionState state) {
    if (state is DetectionDetecting) {
      return PrimaryButton(
        text: AppStrings.stopDetection,
        icon: Icons.stop,
        onPressed: () {
          context.read<DetectionCubit>().stopDetection();
        },
      );
    } else if (state is DetectionCameraReady) {
      return PrimaryButton(
        text: AppStrings.startDetection,
        icon: Icons.play_arrow,
        onPressed: () {
          context.read<DetectionCubit>().startDetection();
        },
      );
    }
    return const SizedBox.shrink();
  }

  String _formatDuration(DateTime startTime) {
    final duration = DateTime.now().difference(startTime);
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryBlue),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryBlue,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
