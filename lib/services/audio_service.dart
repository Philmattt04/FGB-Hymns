// services/audio_service.dart
import 'package:flutter/material.dart';

class AudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  String? _currentPlayingId;
  bool _isPlaying = false;
  
  Future<void> playHymnAudio(String hymnId, String audioUrl) async {
    try {
      if (_currentPlayingId == hymnId && _isPlaying) {
        await _audioPlayer.pause();
        _isPlaying = false;
      } else {
        if (_currentPlayingId != hymnId) {
          await _audioPlayer.play(UrlSource(audioUrl));
        } else {
          await _audioPlayer.resume();
        }
        _currentPlayingId = hymnId;
        _isPlaying = true;
      }
    } catch (e) {
      print('Error playing audio: $e');
      throw Exception('Could not play audio: $e');
    }
  }
  
  Future<void> stopAudio() async {
    await _audioPlayer.stop();
    _isPlaying = false;
  }
  
  void dispose() {
    _audioPlayer.dispose();
  }
}