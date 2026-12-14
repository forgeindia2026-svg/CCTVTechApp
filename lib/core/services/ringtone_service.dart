import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';
import 'ringtone_player_io.dart' if (dart.library.js) 'ringtone_player_web.dart';

class RingtoneService {
  static final RingtoneService _instance = RingtoneService._internal();
  factory RingtoneService() => _instance;
  RingtoneService._internal();

  AudioPlayer? _mobilePlayer;
  bool _isPlaying = false;

  void playIncomingRing() {
    stop();
    _isPlaying = true;
    if (kIsWeb) {
      playWebIncomingRing();
      return;
    }
    try {
      _mobilePlayer ??= AudioPlayer();
      _mobilePlayer!.setReleaseMode(ReleaseMode.loop);
      _mobilePlayer!.play(UrlSource('https://cdn.freesound.org/previews/249/249537_4486188-lq.mp3')).then((_) {
        if (!_isPlaying) {
          _mobilePlayer?.stop();
        }
      }).catchError((_) {});
    } catch (_) {}
  }

  void playOutgoingRing() {
    stop();
    _isPlaying = true;
    if (kIsWeb) {
      playWebOutgoingRing();
      return;
    }
    try {
      _mobilePlayer ??= AudioPlayer();
      _mobilePlayer!.setReleaseMode(ReleaseMode.loop);
      _mobilePlayer!.play(UrlSource('https://cdn.freesound.org/previews/618/618172_11861866-lq.mp3')).then((_) {
        if (!_isPlaying) {
          _mobilePlayer?.stop();
        }
      }).catchError((_) {});
    } catch (_) {}
  }

  void stop() {
    _isPlaying = false;
    if (kIsWeb) {
      stopWebRing();
    }
    try {
      _mobilePlayer?.stop().catchError((_) {});
      _mobilePlayer?.release().catchError((_) {});
    } catch (_) {}
  }
}
