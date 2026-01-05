import 'package:vibration/vibration.dart';

/// Helper class for triggering vibration alerts
class VibrationHelper {
  static bool _isEnabled = true;

  VibrationHelper._();

  /// Enable vibration alerts
  static void enable() {
    _isEnabled = true;
  }

  /// Disable vibration alerts
  static void disable() {
    _isEnabled = false;
  }

  /// Check if vibration is enabled
  static bool get isEnabled => _isEnabled;

  /// Trigger short vibration for warnings
  static Future<void> vibrateShort() async {
    if (!_isEnabled) return;
    
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      await Vibration.vibrate(duration: 200);
    }
  }

  /// Trigger long vibration for alerts
  static Future<void> vibrateLong() async {
    if (!_isEnabled) return;
    
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      await Vibration.vibrate(duration: 500);
    }
  }

  /// Trigger pattern vibration for critical alerts
  static Future<void> vibratePattern() async {
    if (!_isEnabled) return;
    
    final hasVibrator = await Vibration.hasVibrator();
    final hasCustomVibrations = await Vibration.hasCustomVibrationsSupport();
    
    if (hasVibrator == true && hasCustomVibrations == true) {
      // Pattern: vibrate 500ms, pause 200ms, vibrate 500ms
      await Vibration.vibrate(
        pattern: [0, 500, 200, 500],
      );
    } else if (hasVibrator == true) {
      await vibrateLong();
    }
  }

  /// Cancel any ongoing vibration
  static Future<void> cancel() async {
    await Vibration.cancel();
  }
}
