import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/app_settings.dart';
import 'device_name_service.dart';

class SettingsService {
  static const _kDeviceName = 'portline.device_name';
  static const _kPort = 'portline.port';
  static const _kPinEnabled = 'portline.pin_enabled';
  static const _kPinCode = 'portline.pin_code';
  static const _kConvertHeic = 'portline.convert_heic';
  static const _kPreserveMetadata = 'portline.preserve_metadata';
  static const _kAutoSave = 'portline.auto_save';
  static const _kKeepAwake = 'portline.keep_awake';
  static const _kTheme = 'portline.theme';
  static const _kLang = 'portline.lang';
  static const _kOnboardingDone = 'portline.onboarding_done';

  Future<bool> isOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_kOnboardingDone) ?? false;
  }

  Future<void> setOnboardingCompleted(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingDone, value);
  }

  Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_kTheme) ?? ThemePreference.light.index;
    final theme = ThemePreference
        .values[themeIndex.clamp(0, ThemePreference.values.length - 1)];

    var pin = prefs.getString(_kPinCode);
    if (pin == null || pin.length != 6) {
      pin = generatePin();
      await prefs.setString(_kPinCode, pin);
    }

    var savedDeviceName = prefs.getString(_kDeviceName);
    if (savedDeviceName == null ||
        savedDeviceName.trim().isEmpty ||
        savedDeviceName == 'iPhone — Portline' ||
        savedDeviceName == 'Portline Cihazı') {
      savedDeviceName = await DeviceNameService.resolveRealDeviceName();
      await prefs.setString(_kDeviceName, savedDeviceName);
    }

    return AppSettings(
      deviceName: savedDeviceName,
      port: prefs.getInt(_kPort) ?? 8420,
      pinEnabled: prefs.getBool(_kPinEnabled) ?? false,
      pinCode: pin,
      convertHeicToJpg: prefs.getBool(_kConvertHeic) ?? true,
      preserveMetadata: prefs.getBool(_kPreserveMetadata) ?? true,
      autoSaveReceived: prefs.getBool(_kAutoSave) ?? true,
      keepScreenAwake: prefs.getBool(_kKeepAwake) ?? true,
      themePreference: theme,
      languageCode: prefs.getString(_kLang) ?? 'system',
    );
  }

  Future<void> save(AppSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_kDeviceName, settings.deviceName),
      prefs.setInt(_kPort, settings.port),
      prefs.setBool(_kPinEnabled, settings.pinEnabled),
      prefs.setString(_kPinCode, settings.pinCode),
      prefs.setBool(_kConvertHeic, settings.convertHeicToJpg),
      prefs.setBool(_kPreserveMetadata, settings.preserveMetadata),
      prefs.setBool(_kAutoSave, settings.autoSaveReceived),
      prefs.setBool(_kKeepAwake, settings.keepScreenAwake),
      prefs.setInt(_kTheme, settings.themePreference.index),
      prefs.setString(_kLang, settings.languageCode),
    ]);
  }

  String generatePin() {
    final rand = Random.secure();
    return List.generate(6, (_) => rand.nextInt(10)).join();
  }
}
