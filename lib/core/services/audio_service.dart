import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class BrutAudioService {
  static final AudioPlayer _player = AudioPlayer();

  // Using some public clean UI sound assets for now
  static const String _completeSound = 'audio/success.mp3'; // Pop/Success
  static const String _clickSound = 'audio/click.mp3'; // Click
  static const String _deleteSound = 'audio/delete.mp3'; // Subtler pop

  static Future<void> playSuccess() async {
    await HapticFeedback.heavyImpact();
    await _player.play(AssetSource(_completeSound));
  }

  static Future<void> playClick() async {
    await HapticFeedback.lightImpact();
    await _player.play(AssetSource(_clickSound));
  }

  static Future<void> playDelete() async {
    await HapticFeedback.mediumImpact();
    await _player.play(AssetSource(_deleteSound));
  }
}
