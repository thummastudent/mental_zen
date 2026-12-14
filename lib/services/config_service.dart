import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

class ConfigService {
  static bool toneCheckOn = true;

  static Future<void> load() async {
    try {
      final config = FirebaseRemoteConfig.instance;
      await config.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 5),
        minimumFetchInterval: const Duration(minutes: 1),
      ));
      await config.setDefaults({'tone_check_on': true});
      toneCheckOn = config.getBool('tone_check_on');
      await config.fetchAndActivate();
      toneCheckOn = config.getBool('tone_check_on');
    } catch (e) {
      debugPrint('remote config failed: $e');
    }
  }
}
