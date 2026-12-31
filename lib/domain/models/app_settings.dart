enum ThemePreference { system, light, dark }

class AppSettings {
  const AppSettings({
    this.deviceName = 'iPhone — Portline',
    this.port = 8420,
    this.pinEnabled = false,
    this.pinCode = '482910',
    this.convertHeicToJpg = true,
    this.preserveMetadata = true,
    this.autoSaveReceived = true,
    this.keepScreenAwake = true,
    this.themePreference = ThemePreference.light,
    this.languageCode = 'system',
  });

  final String deviceName;
  final int port;
  final bool pinEnabled;
  final String pinCode;
  final bool convertHeicToJpg;
  final bool preserveMetadata;
  final bool autoSaveReceived;
  final bool keepScreenAwake;
  final ThemePreference themePreference;
  final String languageCode;

  AppSettings copyWith({
    String? deviceName,
    int? port,
    bool? pinEnabled,
    String? pinCode,
    bool? convertHeicToJpg,
    bool? preserveMetadata,
    bool? autoSaveReceived,
    bool? keepScreenAwake,
    ThemePreference? themePreference,
    String? languageCode,
  }) {
    return AppSettings(
      deviceName: deviceName ?? this.deviceName,
      port: port ?? this.port,
      pinEnabled: pinEnabled ?? this.pinEnabled,
      pinCode: pinCode ?? this.pinCode,
      convertHeicToJpg: convertHeicToJpg ?? this.convertHeicToJpg,
      preserveMetadata: preserveMetadata ?? this.preserveMetadata,
      autoSaveReceived: autoSaveReceived ?? this.autoSaveReceived,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      themePreference: themePreference ?? this.themePreference,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}
