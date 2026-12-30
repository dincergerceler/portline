import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../data/services/local_server_service.dart';
import '../../../../data/services/settings_service.dart';
import '../../../../domain/models/app_settings.dart';
import '../../../../domain/models/clipboard_entry.dart';
import '../../../../domain/models/transfer_item.dart';

class PortlineViewModel extends ChangeNotifier {
  PortlineViewModel({
    required SettingsService settingsService,
    required LocalServerService serverService,
  })  : _settingsService = settingsService,
        _serverService = serverService {
    _serverService.onStateChanged = notifyListeners;
  }

  final SettingsService _settingsService;
  final LocalServerService _serverService;

  AppSettings _settings = const AppSettings();
  bool _initialized = false;
  bool _isBusy = false;

  AppSettings get settings => _settings;
  bool get initialized => _initialized;
  bool get isBusy => _isBusy;

  bool get isRunning => _serverService.isRunning;
  String get serverUrl => _serverService.serverUrl;
  String get localIp => _serverService.localIp;
  int get activePort => _serverService.activePort;
  int get connectedClients => _serverService.connectedClients;
  String? get lastError => _serverService.lastError;
  List<TransferItem> get files => _serverService.files;
  List<ClipboardEntry> get clipboard => _serverService.clipboard;

  ThemeMode get themeMode {
    return switch (_settings.themePreference) {
      ThemePreference.light => ThemeMode.light,
      ThemePreference.dark => ThemeMode.dark,
      ThemePreference.system => ThemeMode.system,
    };
  }

  Future<void> init() async {
    _settings = await _settingsService.load();
    _initialized = true;
    notifyListeners();
    await _serverService.start(_settings);
  }

  Future<void> toggleServer() async {
    _isBusy = true;
    notifyListeners();
    try {
      if (_serverService.isRunning) {
        await _serverService.stop();
      } else {
        await _serverService.start(_settings);
      }
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<int> pickAndShareFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null || result.files.isEmpty) return 0;

    final selected = result.paths
        .whereType<String>()
        .map(File.new)
        .toList();
    if (selected.isEmpty) return 0;

    if (!_serverService.isRunning) {
      await _serverService.start(_settings);
    }
    await _serverService.addOutgoingFiles(selected);
    return selected.length;
  }

  Future<bool> sendCurrentClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return false;
    _serverService.addClipboard(text, ClipboardSource.device);
    return true;
  }

  void sendTextToClipboard(String text) {
    _serverService.addClipboard(text, ClipboardSource.device);
  }

  void removeFile(String id) {
    _serverService.removeFile(id);
  }

  void clearHistory() {
    _serverService.clearHistory();
  }

  void clearClipboard() {
    _serverService.clearClipboard();
  }

  Future<void> updateSettings(
    AppSettings next, {
    bool restartServer = false,
  }) async {
    _settings = next;
    _serverService.updateSettings(next);
    await _settingsService.save(next);
    notifyListeners();
    if (restartServer && _serverService.isRunning) {
      await _serverService.start(_settings);
    }
  }

  Future<void> regeneratePin() async {
    final nextPin = _settingsService.generatePin();
    await updateSettings(_settings.copyWith(pinCode: nextPin));
  }

  @override
  void dispose() {
    _serverService.stop(notify: false);
    super.dispose();
  }
}
