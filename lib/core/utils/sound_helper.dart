import 'package:audioplayers/audioplayers.dart';
import 'package:drowsiness_detection_app/core/constants/app_assets.dart';

/// Helper class for playing alert sounds
class SoundHelper {
  static final AudioPlayer _audioPlayer = AudioPlayer();
  static bool _isEnabled = true;

  SoundHelper._();

  /// Enable sound alerts
  static void enable() {
    _isEnabled = true;
  }

  /// Disable sound alerts
  static void disable() {
    _isEnabled = false;
  }

  /// Check if sound is enabled
  static bool get isEnabled => _isEnabled;

  /// Play alert sound for drowsy status
  static Future<void> playAlertSound() async {
    if (!_isEnabled) return;
    
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(AppAssets.alertSound.replaceFirst('assets/', '')));
    } catch (e) {
      // TODO: Log error
      print('Error playing alert sound: $e');
    }
  }

  /// Play warning sound for distracted status
  static Future<void> playWarningSound() async {
    if (!_isEnabled) return;
    
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource(AppAssets.warningSound.replaceFirst('assets/', '')));
    } catch (e) {
      // TODO: Log error
      print('Error playing warning sound: $e');
    }
  }

  /// Stop any playing sound
  static Future<void> stop() async {
    await _audioPlayer.stop();
  }

  /// Dispose audio player
  static Future<void> dispose() async {
    await _audioPlayer.dispose();
  }
}
