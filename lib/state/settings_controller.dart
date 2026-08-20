import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/voice_note.dart';

class SettingsController extends ChangeNotifier {
  static const _qualityKey = 'quality';
  static const _echoKey = 'echo_cancel';
  static const _noiseKey = 'noise_suppress';
  static const _autoStartKey = 'auto_start';

  RecordQuality quality = RecordQuality.high;
  bool echoCancel = true;
  bool noiseSuppress = true;
  bool autoStart = true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    quality = RecordQualityX.fromName(prefs.getString(_qualityKey));
    echoCancel = prefs.getBool(_echoKey) ?? true;
    noiseSuppress = prefs.getBool(_noiseKey) ?? true;
    autoStart = prefs.getBool(_autoStartKey) ?? true;
    notifyListeners();
  }

  Future<void> setQuality(RecordQuality value) async {
    quality = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_qualityKey, value.name);
  }

  Future<void> setEchoCancel(bool value) async {
    echoCancel = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_echoKey, value);
  }

  Future<void> setNoiseSuppress(bool value) async {
    noiseSuppress = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_noiseKey, value);
  }

  Future<void> setAutoStart(bool value) async {
    autoStart = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoStartKey, value);
  }
}
