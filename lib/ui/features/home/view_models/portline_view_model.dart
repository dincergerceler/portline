import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:gal/gal.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../../data/services/document_pdf_service.dart';
import '../../../../data/services/live_camera_service.dart';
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
    _serverService.attachCameraService(_cameraService);
    _serverService.onRemoteSnapRequested = () async {
      await captureAndShareLivePhoto();
    };
    _cameraService.addListener(notifyListeners);
  }

  final SettingsService _settingsService;
  final LocalServerService _serverService;
  final LiveCameraService _cameraService = LiveCameraService();
  final ImagePicker _imagePicker = ImagePicker();

  AppSettings _settings = const AppSettings();
  bool _initialized = false;
  bool _onboardingCompleted = true;
  bool _isBusy = false;
  bool _userStopped = false;

  AppSettings get settings => _settings;
  bool get initialized => _initialized;
  bool get showOnboarding => _initialized && !_onboardingCompleted;
  bool get isBusy => _isBusy;

  bool get isRunning => _serverService.isRunning;
  String get serverUrl => _serverService.serverUrl;
  String get localIp => _serverService.localIp;
  int get activePort => _serverService.activePort;
  bool get isHotspotMode => _serverService.isHotspotMode;
  bool get isPcCameraLive => _serverService.isPcCameraLive;
  Uint8List? get latestPcFrame => _serverService.latestPcFrame;
  Stream<Uint8List> get pcFrameStream => _serverService.pcFrameStream;
  ActiveTransferProgress? get activeTransfer => _serverService.activeTransfer;
  LiveCameraService get cameraService => _cameraService;

  Future<bool> savePcCameraSnapshot() async {
    final frame = _serverService.latestPcFrame;
    if (frame == null) return false;
    try {
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) return false;
      }
      final tmp = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final file = File(p.join(tmp.path, 'PC_Camera_$ts.jpg'));
      await file.writeAsBytes(frame);
      await Gal.putImage(file.path);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> startLiveCamera() async {
    if (!_serverService.isRunning) {
      _userStopped = false;
      await _serverService.start(_settings);
    }
    await _cameraService.startLive();
    await _syncWakelock();
  }

  Future<bool> captureAndShareLivePhoto() async {
    final file = await _cameraService.captureHighResPhoto();
    if (file == null) return false;
    final prepared = await _prepareOutgoingFiles([file]);
    await _serverService.addOutgoingFiles(prepared);
    return true;
  }

  void stopPcCamera() {
    _serverService.stopPcCameraFromPhone();
  }
  int get connectedClients => _serverService.connectedClients;
  String? get connectedPcName => _serverService.connectedPcName;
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
    _onboardingCompleted = await _settingsService.isOnboardingCompleted();
    try {
      final iconData = await rootBundle.load('assets/icon/app_icon.png');
      _serverService.setAppIconBytes(iconData.buffer.asUint8List());
    } catch (_) {}
    _initialized = true;
    notifyListeners();
    await _serverService.start(_settings);
    await _syncWakelock();
  }

  Future<void> _syncWakelock() async {
    try {
      if (_serverService.isRunning && _settings.keepScreenAwake) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
  }

  /// Automatically rebinds the local HTTP server when returning from iOS
  /// background/lock screen and resumes live camera if it was active.
  Future<void> onAppResumed() async {
    if (!_initialized || _userStopped) return;
    await _serverService.rebindPreservingState(_settings);
    if (_cameraService.isLive) {
      await _cameraService.startLive();
    }
  }

  /// Manual 1-tap reconnect / refresh IP on Wi-Fi switch.
  Future<void> reconnectNow() async {
    _isBusy = true;
    _userStopped = false;
    notifyListeners();
    try {
      await _serverService.start(_settings);
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Opens the Portline folder directly in the iOS Files app (or Windows Explorer).
  Future<bool> openReceivedFolder() async {
    try {
      final folderPath = await _serverService.getReceivedFolderPath();
      if (Platform.isIOS) {
        final uri = Uri.parse('shareddocuments://$folderPath');
        if (await canLaunchUrl(uri)) {
          return launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        final fallback = Uri.parse('shareddocuments://');
        return launchUrl(fallback, mode: LaunchMode.externalApplication);
      }
      if (Platform.isWindows) {
        await Process.start('explorer.exe', [folderPath]);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> completeOnboarding() async {
    _onboardingCompleted = true;
    await _settingsService.setOnboardingCompleted(true);
    notifyListeners();
  }

  void replayOnboarding() {
    _onboardingCompleted = false;
    notifyListeners();
  }

  Future<void> toggleServer() async {
    _isBusy = true;
    notifyListeners();
    try {
      if (_serverService.isRunning) {
        _userStopped = true;
        await _serverService.stop();
      } else {
        _userStopped = false;
        await _serverService.start(_settings);
      }
      await _syncWakelock();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  /// Opens the native Files / Documents picker.
  Future<int> pickAndShareFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null || result.files.isEmpty) return 0;

    final selected = result.paths.whereType<String>().map(File.new).toList();
    return _shareSelectedFiles(selected);
  }

  /// Opens the native iOS/Android Photos & Videos gallery directly.
  Future<int> pickPhotosAndVideos() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.media,
        allowMultiple: true,
      );
      if (result == null || result.files.isEmpty) return 0;
      final selected = result.paths.whereType<String>().map(File.new).toList();
      return _shareSelectedFiles(selected);
    }

    final media = await _imagePicker.pickMultipleMedia();
    if (media.isEmpty) return 0;
    final selected = media.map((x) => File(x.path)).toList();
    return _shareSelectedFiles(selected);
  }

  /// Captures a photo directly with the iPhone camera and shares it to PC.
  Future<int> capturePhoto() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      return pickPhotosAndVideos();
    }
    final photo = await _imagePicker.pickImage(source: ImageSource.camera);
    if (photo == null) return 0;
    return _shareSelectedFiles([File(photo.path)]);
  }

  /// Captures a document with the iPhone camera, enhances clarity, converts
  /// it to a clean A4-fitted PDF, and immediately shares it to PC.
  Future<int> scanDocumentToPdf() async {
    File? source;
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result == null || result.files.isEmpty || result.files.first.path == null) {
        return 0;
      }
      source = File(result.files.first.path!);
    } else {
      final photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
      );
      if (photo == null) return 0;
      source = File(photo.path);
    }

    final pdfFile = await DocumentPdfService.imageToPdf(source);
    if (pdfFile == null) return 0;
    return _shareSelectedFiles([pdfFile]);
  }

  Future<int> _shareSelectedFiles(List<File> selected) async {
    if (selected.isEmpty) return 0;
    if (!_serverService.isRunning) {
      await _serverService.start(_settings);
      await _syncWakelock();
    }
    try {
      final prepared = await _prepareOutgoingFiles(selected);
      await _serverService.addOutgoingFiles(prepared);
      return prepared.length;
    } finally {
      _serverService.setActiveTransfer(null);
    }
  }

  /// Converts HEIC/HEIF photos to high-quality JPG on iOS/Android when
  /// "Convert HEIC → JPG" is enabled, preserving EXIF if configured.
  Future<List<File>> _prepareOutgoingFiles(List<File> files) async {
    if (!_settings.convertHeicToJpg ||
        !(Platform.isIOS || Platform.isAndroid)) {
      return files;
    }

    final result = <File>[];
    final tempDir = await getTemporaryDirectory();

    for (var i = 0; i < files.length; i++) {
      final file = files[i];
      _serverService.setActiveTransfer(ActiveTransferProgress(
        fileName: p.basename(file.path),
        direction: TransferDirection.outgoing,
        bytesTransferred: i + 1,
        totalBytes: files.length,
        bytesPerSecond: 0,
        isPreparing: true,
      ));
      final ext = p.extension(file.path).toLowerCase();
      if (ext == '.heic' || ext == '.heif') {
        try {
          final now = DateTime.now();
          final stamp =
              '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}_${result.length}';
          final stem = p.basenameWithoutExtension(file.path);
          final outName = stem.startsWith('image_picker_')
              ? 'Photo_$stamp.jpg'
              : '$stem.jpg';
          final targetPath = p.join(tempDir.path, outName);
          final converted = await FlutterImageCompress.compressAndGetFile(
            file.path,
            targetPath,
            format: CompressFormat.jpeg,
            quality: 92,
            keepExif: _settings.preserveMetadata,
          );
          if (converted != null) {
            result.add(File(converted.path));
            continue;
          }
        } catch (_) {}
      }
      result.add(file);
    }
    return result;
  }

  /// Saves an image or video directly to the iPhone/Android Photos library.
  Future<bool> saveMediaToGallery(TransferItem item) async {
    try {
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: false);
        if (!granted) return false;
      }
      if (item.mimeType.startsWith('video/')) {
        await Gal.putVideo(item.path);
      } else {
        await Gal.putImage(item.path);
      }
      return true;
    } catch (_) {
      return false;
    }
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

  void clearFiles() {
    _serverService.clearFiles();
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
    await _syncWakelock();
  }

  Future<void> regeneratePin() async {
    final nextPin = _settingsService.generatePin();
    await updateSettings(_settings.copyWith(pinCode: nextPin));
  }

  @override
  void dispose() {
    _cameraService.removeListener(notifyListeners);
    _cameraService.dispose();
    WakelockPlus.disable().catchError((_) {});
    _serverService.stop(notify: false);
    super.dispose();
  }
}
