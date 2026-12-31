import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

/// Resolves the real user-assigned device name (iOS Settings › General › About › Name)
/// with clean hardware model fallback on iOS 16+ when Apple masks generic "iPhone".
class DeviceNameService {
  static Future<String> resolveRealDeviceName() async {
    try {
      final plugin = DeviceInfoPlugin();
      if (Platform.isIOS) {
        final info = await plugin.iosInfo;
        final rawName = info.name.trim();
        if (rawName.isNotEmpty &&
            rawName.toLowerCase() != 'iphone' &&
            rawName.toLowerCase() != 'ipad') {
          return rawName;
        }
        final mapped = _iosModelMap[info.utsname.machine];
        if (mapped != null) return mapped;
        return rawName.isNotEmpty ? rawName : 'iPhone';
      }
      if (Platform.isAndroid) {
        final info = await plugin.androidInfo;
        final model = '${info.brand} ${info.model}'.trim();
        return model.isNotEmpty ? model : 'Android';
      }
      if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
        final host = Platform.localHostname.trim();
        if (host.isNotEmpty) return host;
      }
    } catch (_) {}
    return 'iPhone';
  }

  static const Map<String, String> _iosModelMap = {
    'iPhone12,1': 'iPhone 11',
    'iPhone12,3': 'iPhone 11 Pro',
    'iPhone12,5': 'iPhone 11 Pro Max',
    'iPhone13,1': 'iPhone 12 mini',
    'iPhone13,2': 'iPhone 12',
    'iPhone13,3': 'iPhone 12 Pro',
    'iPhone13,4': 'iPhone 12 Pro Max',
    'iPhone14,2': 'iPhone 13 Pro',
    'iPhone14,3': 'iPhone 13 Pro Max',
    'iPhone14,4': 'iPhone 13 mini',
    'iPhone14,5': 'iPhone 13',
    'iPhone14,6': 'iPhone SE',
    'iPhone14,7': 'iPhone 14',
    'iPhone14,8': 'iPhone 14 Plus',
    'iPhone15,2': 'iPhone 14 Pro',
    'iPhone15,3': 'iPhone 14 Pro Max',
    'iPhone15,4': 'iPhone 15',
    'iPhone15,5': 'iPhone 15 Plus',
    'iPhone16,1': 'iPhone 15 Pro',
    'iPhone16,2': 'iPhone 15 Pro Max',
    'iPhone17,1': 'iPhone 16 Pro',
    'iPhone17,2': 'iPhone 16 Pro Max',
    'iPhone17,3': 'iPhone 16',
    'iPhone17,4': 'iPhone 16 Plus',
    'iPhone17,5': 'iPhone 16e',
  };
}
