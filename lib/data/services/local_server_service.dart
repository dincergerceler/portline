import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/app_settings.dart';
import '../../domain/models/clipboard_entry.dart';
import '../../domain/models/transfer_item.dart';
import '../../ui/core/l10n/app_strings.dart';
import 'live_camera_service.dart';
import 'web_companion_html.dart';

typedef ServerStateCallback = void Function();
typedef RemoteSnapCallback = Future<void> Function();

class ActiveTransferProgress {
  const ActiveTransferProgress({
    required this.fileName,
    required this.direction,
    required this.bytesTransferred,
    required this.totalBytes,
    required this.bytesPerSecond,
    this.isPreparing = false,
  });

  final String fileName;
  final TransferDirection direction;
  final int bytesTransferred;
  final int totalBytes;
  final double bytesPerSecond;
  final bool isPreparing;

  double get fraction =>
      totalBytes > 0 ? (bytesTransferred / totalBytes).clamp(0.0, 1.0) : 0.0;

  int get percent => (fraction * 100).round();

  String get formattedSpeed {
    if (bytesPerSecond >= 1024 * 1024) {
      return '${(bytesPerSecond / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    }
    if (bytesPerSecond >= 1024) {
      return '${(bytesPerSecond / 1024).toStringAsFixed(0)} KB/s';
    }
    return '${bytesPerSecond.toStringAsFixed(0)} B/s';
  }

  int? get etaSeconds {
    if (totalBytes <= 0 || bytesPerSecond <= 1) return null;
    final remaining = totalBytes - bytesTransferred;
    if (remaining <= 0) return 0;
    return (remaining / bytesPerSecond).ceil();
  }

  Map<String, dynamic> toJson() => {
        'fileName': fileName,
        'direction': direction.name,
        'bytesTransferred': bytesTransferred,
        'totalBytes': totalBytes,
        'percent': percent,
        'bytesPerSecond': bytesPerSecond,
        'etaSeconds': etaSeconds,
        'isPreparing': isPreparing,
      };
}

class LocalServerService {
  HttpServer? _server;
  final Set<WebSocket> _sockets = {};
  final Map<WebSocket, String> _socketPcNames = {};
  final Map<WebSocket, bool> _socketCustomName = {};
  final Set<WebSocket> _videoSockets = {};
  final Set<WebSocket> _pcVideoSockets = {};
  final StreamController<Uint8List> _pcFrameController =
      StreamController<Uint8List>.broadcast();
  Uint8List? _latestPcFrame;
  ActiveTransferProgress? _activeTransfer;
  final List<TransferItem> _files = [];
  final List<ClipboardEntry> _clipboard = [];

  AppSettings _settings = const AppSettings();
  LiveCameraService? _cameraService;
  StreamSubscription<Uint8List>? _videoBroadcastSub;
  RemoteSnapCallback? onRemoteSnapRequested;
  Uint8List? _appIconBytes;
  String _localIp = '127.0.0.1';
  int _activePort = 8420;
  bool _isHotspotMode = false;
  String? _lastError;
  bool _isRebinding = false;
  ServerStateCallback? onStateChanged;

  void attachCameraService(LiveCameraService camera) {
    _cameraService = camera;
    _videoBroadcastSub?.cancel();
    _videoBroadcastSub = camera.frameStream.listen((jpegBytes) {
      if (_videoSockets.isEmpty) return;
      for (final ws in _videoSockets.toList()) {
        try {
          ws.add(jpegBytes);
        } catch (_) {
          _videoSockets.remove(ws);
        }
      }
    });
    camera.addListener(_broadcastState);
  }

  void setAppIconBytes(Uint8List bytes) {
    _appIconBytes = bytes;
  }

  bool get isRunning => _server != null;
  String get localIp => _localIp;
  int get activePort => _activePort;
  bool get isHotspotMode => _isHotspotMode;
  String get serverUrl => 'http://$_localIp:$_activePort';
  int get connectedClients => _sockets.length;
  String? get connectedPcName =>
      _socketPcNames.isEmpty ? null : _socketPcNames.values.last;
  bool get isPcCameraLive => _pcVideoSockets.isNotEmpty;
  Uint8List? get latestPcFrame => _latestPcFrame;
  Stream<Uint8List> get pcFrameStream => _pcFrameController.stream;
  ActiveTransferProgress? get activeTransfer => _activeTransfer;

  void setActiveTransfer(ActiveTransferProgress? progress) {
    _activeTransfer = progress;
    _broadcastProgress(progress);
    onStateChanged?.call();
  }

  void _broadcastProgress(ActiveTransferProgress? progress) {
    if (_sockets.isEmpty) return;
    final payload = jsonEncode({'activeTransfer': progress?.toJson()});
    for (final socket in _sockets.toList()) {
      try {
        socket.add(payload);
      } catch (_) {
        _sockets.remove(socket);
      }
    }
  }
  String? get lastError => _lastError;
  List<TransferItem> get files => List.unmodifiable(_files);
  List<ClipboardEntry> get clipboard => List.unmodifiable(_clipboard);

  void updateSettings(AppSettings settings) {
    _settings = settings;
    _broadcastState();
  }

  /// Rebinds the HTTP server cleanly after iOS resumes from background,
  /// waiting briefly for iOS Wi-Fi stack wake-up and keeping all history intact.
  Future<void> rebindPreservingState(AppSettings settings) async {
    if (_isRebinding) return;
    _isRebinding = true;
    try {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await start(settings);
    } finally {
      _isRebinding = false;
    }
  }

  Future<String> getReceivedFolderPath() async {
    final dir = await _receivedDirectory();
    return dir.path;
  }

  Future<String> resolveLocalIp() async {
    _isHotspotMode = false;
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      );
      String? wifiEn0;
      String? hotspotBridge;
      String? preferred;
      String? fallback;
      for (final iface in interfaces) {
        final name = iface.name.toLowerCase();
        final isHotspotIface = name.startsWith('bridge') ||
            name.startsWith('ap') ||
            name.contains('hotspot');
        final isVirtual = !isHotspotIface &&
            (name.contains('virtual') ||
                name.contains('vmware') ||
                name.contains('vethernet') ||
                name.contains('docker') ||
                name.contains('wsl') ||
                name.startsWith('utun') ||
                name.startsWith('pdp_ip') ||
                name.startsWith('awdl') ||
                name.startsWith('llw'));
        for (final addr in iface.addresses) {
          final ip = addr.address;
          if (ip.startsWith('169.254.')) continue;
          if (isHotspotIface || ip == '172.20.10.1') {
            hotspotBridge ??= ip;
          } else if (name == 'en0' ||
              name == 'wlan0' ||
              name.contains('wi-fi')) {
            wifiEn0 ??= ip;
          } else if (!isVirtual &&
              (ip.startsWith('192.168.') || ip.startsWith('10.'))) {
            preferred ??= ip;
          } else if (!isVirtual) {
            fallback ??= ip;
          }
        }
      }
      if (wifiEn0 != null) {
        _isHotspotMode = false;
        return wifiEn0;
      }
      if (hotspotBridge != null) {
        _isHotspotMode = true;
        return hotspotBridge;
      }
      return preferred ?? fallback ?? '127.0.0.1';
    } catch (_) {
      return '127.0.0.1';
    }
  }

  Future<bool> start(AppSettings settings) async {
    _settings = settings;
    _lastError = null;
    await stop(notify: false);

    _localIp = await resolveLocalIp();

    // Retry binding the configured port up to 3 times (handles iOS TIME_WAIT
    // right after returning from background) before falling back to port 0.
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        _server = await HttpServer.bind(
          InternetAddress.anyIPv4,
          settings.port,
          shared: true,
        );
        _activePort = _server!.port;
        break;
      } catch (_) {
        if (attempt < 2) {
          await Future<void>.delayed(const Duration(milliseconds: 200));
        }
      }
    }

    if (_server == null) {
      try {
        _server = await HttpServer.bind(InternetAddress.anyIPv4, 0);
        _activePort = _server!.port;
      } catch (e) {
        _lastError = e.toString();
        onStateChanged?.call();
        return false;
      }
    }

    _server!.listen(_handleRequest);
    onStateChanged?.call();
    return true;
  }

  Future<void> stop({bool notify = true}) async {
    for (final socket in _sockets.toList()) {
      try {
        await socket.close();
      } catch (_) {}
    }
    _sockets.clear();
    _socketPcNames.clear();
    _socketCustomName.clear();
    for (final socket in _videoSockets.toList()) {
      try {
        await socket.close();
      } catch (_) {}
    }
    _videoSockets.clear();
    for (final socket in _pcVideoSockets.toList()) {
      try {
        await socket.close();
      } catch (_) {}
    }
    _pcVideoSockets.clear();
    _latestPcFrame = null;
    if (_server != null) {
      await _server!.close(force: true);
      _server = null;
    }
    if (notify) {
      onStateChanged?.call();
    }
  }

  Future<void> addOutgoingFiles(List<File> files) async {
    for (final file in files) {
      if (!await file.exists()) continue;
      final stat = await file.stat();
      final rawName = p.basename(file.path);
      final mime = lookupMimeType(file.path) ?? 'application/octet-stream';
      final name = _cleanDisplayName(rawName, mime);
      final item = TransferItem(
        id: '${DateTime.now().microsecondsSinceEpoch}_${_files.length}',
        name: name,
        path: file.path,
        sizeBytes: stat.size,
        mimeType: mime,
        direction: TransferDirection.outgoing,
        createdAt: DateTime.now(),
      );
      _files.insert(0, item);
    }
    _broadcastState();
    onStateChanged?.call();
  }

  String _cleanDisplayName(String rawName, String mime) {
    if (!rawName.startsWith('image_picker_')) return rawName;
    final now = DateTime.now();
    final stamp =
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
    final ext = p.extension(rawName).toLowerCase();
    final prefix = mime.startsWith('video/') ? 'Video' : 'Photo';
    return '${prefix}_$stamp${ext.isNotEmpty ? ext : '.jpg'}';
  }

  void addClipboard(String text, ClipboardSource source) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _clipboard.insert(
      0,
      ClipboardEntry(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        text: trimmed,
        source: source,
        createdAt: DateTime.now(),
      ),
    );
    _broadcastState();
    onStateChanged?.call();
  }

  void stopPcCameraFromPhone() {
    final payload = jsonEncode({'action': 'stopPcCamera'});
    for (final ws in _sockets.toList()) {
      try {
        ws.add(payload);
      } catch (_) {}
    }
    for (final ws in _pcVideoSockets.toList()) {
      try {
        ws.close();
      } catch (_) {}
    }
    _pcVideoSockets.clear();
    _latestPcFrame = null;
    onStateChanged?.call();
  }

  void removeFile(String id) {
    _files.removeWhere((item) => item.id == id);
    _broadcastState();
    onStateChanged?.call();
  }

  void clearFiles() {
    _files.clear();
    _broadcastState();
    onStateChanged?.call();
  }

  void clearHistory() {
    _files.clear();
    _clipboard.clear();
    _broadcastState();
    onStateChanged?.call();
  }

  void clearClipboard() {
    _clipboard.clear();
    _broadcastState();
    onStateChanged?.call();
  }

  bool _isAuthorized(HttpRequest req) {
    if (!_settings.pinEnabled) return true;
    final headerPin = req.headers.value('X-Portline-Pin');
    final queryPin = req.uri.queryParameters['pin'];
    return headerPin == _settings.pinCode || queryPin == _settings.pinCode;
  }

  Future<void> _handleRequest(HttpRequest req) async {
    final path = req.uri.path;

    try {
      if (path == '/' && req.method == 'GET') {
        req.response.headers.contentType = ContentType.html;
        req.response.write(
          buildWebCompanionHtml(
            deviceName: _settings.deviceName,
            pinRequired: _settings.pinEnabled,
            languageCode:
                AppStrings.resolveLanguageCode(_settings.languageCode),
          ),
        );
        await req.response.close();
        return;
      }

      if ((path == '/favicon.png' || path == '/favicon.ico') &&
          req.method == 'GET') {
        if (_appIconBytes != null) {
          req.response.headers.set(HttpHeaders.contentTypeHeader, 'image/png');
          req.response.headers.set(
            HttpHeaders.cacheControlHeader,
            'public, max-age=86400',
          );
          req.response.add(_appIconBytes!);
          await req.response.close();
          return;
        }
        req.response.statusCode = HttpStatus.notFound;
        await req.response.close();
        return;
      }

      if (path == '/manifest.json' && req.method == 'GET') {
        req.response.headers.set(
          HttpHeaders.contentTypeHeader,
          'application/manifest+json; charset=utf-8',
        );
        req.response.write(jsonEncode({
          'name': 'Portline — ${_settings.deviceName}',
          'short_name': 'Portline',
          'description':
              'Local Wi-Fi bridge between iPhone and Windows. Zero cloud, original quality.',
          'start_url': '/',
          'display': 'standalone',
          'background_color': '#F2F2F7',
          'theme_color': '#007AFF',
          'icons': [
            {
              'src': '/favicon.png',
              'sizes': '512x512',
              'type': 'image/png',
              'purpose': 'any maskable',
            },
          ],
        }));
        await req.response.close();
        return;
      }

      if (path == '/api/info' && req.method == 'GET') {
        await _sendJson(req, {
          'deviceName': _settings.deviceName,
          'pinRequired': _settings.pinEnabled,
          'lang': AppStrings.resolveLanguageCode(_settings.languageCode),
          'cameraLive': _cameraService?.isLive ?? false,
          'cameraFlash': _cameraService?.flashOn ?? false,
          'cameraFront': _cameraService?.isFrontCamera ?? false,
          'camCallbacks': _cameraService?.callbackCount ?? 0,
          'camFrames': _cameraService?.encodedFrameCount ?? 0,
          'camInfo': _cameraService?.lastFrameInfo ?? 'none',
          'version': '1.0.0',
        });
        return;
      }

      if (path == '/api/auth' && req.method == 'POST') {
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final pin = (data['pin'] ?? '').toString().trim();
        if (!_settings.pinEnabled || pin == _settings.pinCode) {
          await _sendJson(req, {'ok': true});
        } else {
          req.response.statusCode = HttpStatus.unauthorized;
          await _sendJson(req, {'ok': false});
        }
        return;
      }

      if (path == '/ws') {
        if (!_isAuthorized(req)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await req.response.close();
          return;
        }
        final socket = await WebSocketTransformer.upgrade(req);
        _sockets.add(socket);
        final remoteAddr = req.connectionInfo?.remoteAddress;
        if (remoteAddr != null) {
          _resolveClientHostname(socket, remoteAddr);
        }
        onStateChanged?.call();
        socket.add(_encodedState());
        socket.listen(
          (raw) {
            if (raw is String) {
              try {
                final data = jsonDecode(raw) as Map<String, dynamic>;
                if (data['action'] == 'clientHello') {
                  final incoming = (data['name'] ?? '').toString().trim();
                  final isCustom = data['custom'] == true;
                  if (incoming.isNotEmpty) {
                    if (isCustom || !_socketPcNames.containsKey(socket)) {
                      _socketPcNames[socket] = incoming;
                      _socketCustomName[socket] = isCustom;
                      onStateChanged?.call();
                    }
                  }
                }
              } catch (_) {}
            }
          },
          onDone: () {
            _sockets.remove(socket);
            _socketPcNames.remove(socket);
            _socketCustomName.remove(socket);
            onStateChanged?.call();
          },
          onError: (_) {
            _sockets.remove(socket);
            _socketPcNames.remove(socket);
            _socketCustomName.remove(socket);
            onStateChanged?.call();
          },
        );
        return;
      }

      if (!_isAuthorized(req)) {
        req.response.statusCode = HttpStatus.unauthorized;
        await _sendJson(req, {'error': 'PIN required'});
        return;
      }

      if (path == '/ws/video') {
        if (!_isAuthorized(req)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await req.response.close();
          return;
        }
        final socket = await WebSocketTransformer.upgrade(req);
        _videoSockets.add(socket);
        final latest = _cameraService?.latestFrame;
        if (latest != null) {
          try {
            socket.add(latest);
          } catch (_) {}
        }
        socket.listen(
          (_) {},
          onDone: () => _videoSockets.remove(socket),
          onError: (_) => _videoSockets.remove(socket),
        );
        return;
      }

      if (path == '/ws/pc-video') {
        if (!_isAuthorized(req)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await req.response.close();
          return;
        }
        final socket = await WebSocketTransformer.upgrade(req);
        _pcVideoSockets.add(socket);
        onStateChanged?.call();
        socket.listen(
          (data) {
            if (data is List<int> && data.isNotEmpty) {
              final bytes = Uint8List.fromList(data);
              _latestPcFrame = bytes;
              if (!_pcFrameController.isClosed) {
                _pcFrameController.add(bytes);
              }
            }
          },
          onDone: () {
            _pcVideoSockets.remove(socket);
            if (_pcVideoSockets.isEmpty) _latestPcFrame = null;
            onStateChanged?.call();
          },
          onError: (_) {
            _pcVideoSockets.remove(socket);
            if (_pcVideoSockets.isEmpty) _latestPcFrame = null;
            onStateChanged?.call();
          },
        );
        return;
      }

      if (path == '/api/camera/frame' && req.method == 'GET') {
        if (!_isAuthorized(req)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await req.response.close();
          return;
        }
        final frame = _cameraService?.latestFrame;
        if (frame == null) {
          req.response.statusCode = HttpStatus.noContent;
          await req.response.close();
          return;
        }
        req.response.headers.set(HttpHeaders.contentTypeHeader, 'image/jpeg');
        req.response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
        req.response.headers.contentLength = frame.length;
        req.response.add(frame);
        await req.response.close();
        return;
      }

      if (path == '/api/camera/stream' && req.method == 'GET') {
        if (!_isAuthorized(req)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await req.response.close();
          return;
        }
        final cam = _cameraService;
        if (cam == null || !cam.isLive) {
          req.response.statusCode = HttpStatus.serviceUnavailable;
          await req.response.close();
          return;
        }
        req.response.bufferOutput = false;
        req.response.headers.set(
          HttpHeaders.contentTypeHeader,
          'multipart/x-mixed-replace; boundary=portlineframe',
        );
        req.response.headers.set(HttpHeaders.cacheControlHeader, 'no-cache');
        req.response.headers.set(HttpHeaders.connectionHeader, 'keep-alive');

        void writeFrame(Uint8List jpeg) {
          try {
            req.response.write(
              '--portlineframe\r\n'
              'Content-Type: image/jpeg\r\n'
              'Content-Length: ${jpeg.length}\r\n\r\n',
            );
            req.response.add(jpeg);
            req.response.write('\r\n');
          } catch (_) {}
        }

        if (cam.latestFrame != null) {
          writeFrame(cam.latestFrame!);
        }
        final sub = cam.frameStream.listen(writeFrame);
        try {
          await req.response.done;
        } catch (_) {} finally {
          await sub.cancel();
        }
        return;
      }

      if (path == '/api/camera/control' && req.method == 'POST') {
        if (!_isAuthorized(req)) {
          req.response.statusCode = HttpStatus.unauthorized;
          await _sendJson(req, {'error': 'PIN required'});
          return;
        }
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final action = (data['action'] ?? '').toString();
        final cam = _cameraService;
        if (cam != null && cam.isLive) {
          if (action == 'flip') {
            await cam.flipCamera();
          } else if (action == 'flash') {
            await cam.toggleFlash();
          } else if (action == 'stop') {
            await cam.stopLive();
          } else if (action == 'snap' && onRemoteSnapRequested != null) {
            await onRemoteSnapRequested!();
          }
        }
        await _sendJson(req, {'ok': true});
        return;
      }

      if (path == '/api/files' && req.method == 'GET') {
        await _sendJson(req, _files.map((e) => e.toJson()).toList());
        return;
      }

      if (path == '/api/files' && req.method == 'DELETE') {
        clearFiles();
        await _sendJson(req, {'ok': true});
        return;
      }

      if (path.startsWith('/api/files/') && req.method == 'DELETE') {
        final id = Uri.decodeComponent(path.substring('/api/files/'.length));
        removeFile(id);
        await _sendJson(req, {'ok': true});
        return;
      }

      if (path == '/api/files/zip' && req.method == 'GET') {
        if (_files.isEmpty) {
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
          return;
        }
        final archive = Archive();
        final usedNames = <String>{};
        for (final item in _files) {
          final file = File(item.path);
          if (!await file.exists()) continue;
          final bytes = await file.readAsBytes();
          var entryName = item.name;
          var counter = 1;
          while (usedNames.contains(entryName)) {
            final stem = p.basenameWithoutExtension(item.name);
            final ext = p.extension(item.name);
            entryName = '${stem}_$counter$ext';
            counter++;
          }
          usedNames.add(entryName);
          archive.addFile(ArchiveFile(entryName, bytes.length, bytes));
        }
        final zipBytes = ZipEncoder().encode(archive);
        req.response.headers.set(
          HttpHeaders.contentTypeHeader,
          'application/zip',
        );
        req.response.headers.set(
          'Content-Disposition',
          'attachment; filename="Portline_Files.zip"',
        );
        req.response.headers.contentLength = zipBytes.length;
        req.response.add(zipBytes);
        await req.response.close();
        return;
      }

      if (path.startsWith('/api/files/') && req.method == 'GET') {
        final id = Uri.decodeComponent(path.substring('/api/files/'.length));
        final match = _files.where((f) => f.id == id).firstOrNull;
        if (match == null) {
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
          return;
        }
        final file = File(match.path);
        if (!await file.exists()) {
          req.response.statusCode = HttpStatus.notFound;
          await req.response.close();
          return;
        }
        final fileLength = await file.length();
        final isInline = req.uri.queryParameters['inline'] == '1';
        req.response.headers.set(
          HttpHeaders.contentTypeHeader,
          match.mimeType,
        );
        req.response.headers.set(HttpHeaders.acceptRangesHeader, 'bytes');
        req.response.headers.set(
          'Content-Disposition',
          '${isInline ? 'inline' : 'attachment'}; filename*=UTF-8\'\'${Uri.encodeComponent(match.name)}',
        );

        final rangeHeader = req.headers.value(HttpHeaders.rangeHeader);
        if (rangeHeader != null &&
            rangeHeader.startsWith('bytes=') &&
            fileLength > 0) {
          final parts = rangeHeader.substring(6).split('-');
          final start = int.tryParse(parts[0]) ?? 0;
          final parsedEnd = parts.length > 1 && parts[1].isNotEmpty
              ? int.tryParse(parts[1])
              : null;
          final end = (parsedEnd ?? (fileLength - 1)).clamp(start, fileLength - 1);
          final chunkLength = end - start + 1;
          req.response.statusCode = HttpStatus.partialContent;
          req.response.headers.set(
            HttpHeaders.contentRangeHeader,
            'bytes $start-$end/$fileLength',
          );
          req.response.headers.contentLength = chunkLength;
          await file.openRead(start, end + 1).pipe(req.response);
          return;
        }

        req.response.headers.contentLength = fileLength;
        // Track live outgoing download progress for non-inline downloads so BOTH
        // iPhone and PC see real-time speed & ETA while pulling files from iPhone.
        if (!isInline && fileLength > 0) {
          final sw = Stopwatch()..start();
          var sentBytes = 0;
          var lastNotifyMs = 0;
          setActiveTransfer(ActiveTransferProgress(
            fileName: match.name,
            direction: TransferDirection.outgoing,
            bytesTransferred: 0,
            totalBytes: fileLength,
            bytesPerSecond: 0,
          ));
          try {
            await for (final chunk in file.openRead()) {
              req.response.add(chunk);
              sentBytes += chunk.length;
              final elapsedMs = sw.elapsedMilliseconds;
              if (elapsedMs - lastNotifyMs >= 150) {
                lastNotifyMs = elapsedMs;
                final bps =
                    elapsedMs > 0 ? (sentBytes * 1000.0 / elapsedMs) : 0.0;
                setActiveTransfer(ActiveTransferProgress(
                  fileName: match.name,
                  direction: TransferDirection.outgoing,
                  bytesTransferred: sentBytes,
                  totalBytes: fileLength,
                  bytesPerSecond: bps,
                ));
              }
            }
            await req.response.close();
          } finally {
            sw.stop();
            setActiveTransfer(null);
          }
          return;
        }
        await file.openRead().pipe(req.response);
        return;
      }

      if (path == '/api/upload' && req.method == 'POST') {
        final encodedName = req.headers.value('X-File-Name') ?? 'file';
        String rawName;
        try {
          rawName = Uri.decodeComponent(encodedName);
        } catch (_) {
          rawName = encodedName;
        }
        final safeName =
            p.basename(rawName).replaceAll(RegExp(r'[<>:"/\\|?*]'), '_');

        final dir = await _receivedDirectory();
        var targetPath = p.join(dir.path, safeName);
        if (await File(targetPath).exists()) {
          final ts = DateTime.now().millisecondsSinceEpoch;
          final stem = p.basenameWithoutExtension(safeName);
          final ext = p.extension(safeName);
          targetPath = p.join(dir.path, '${stem}_$ts$ext');
        }

        final outFile = File(targetPath);
        final raf = await outFile.open(mode: FileMode.write);
        final expectedTotal = req.contentLength > 0 ? req.contentLength : 0;
        final sw = Stopwatch()..start();
        var lastNotifyMs = 0;
        var totalBytes = 0;
        var completed = false;
        setActiveTransfer(ActiveTransferProgress(
          fileName: safeName,
          direction: TransferDirection.incoming,
          bytesTransferred: 0,
          totalBytes: expectedTotal,
          bytesPerSecond: 0,
        ));
        try {
          await for (final chunk in req) {
            await raf.writeFrom(chunk);
            totalBytes += chunk.length;
            final elapsedMs = sw.elapsedMilliseconds;
            if (elapsedMs - lastNotifyMs >= 150) {
              lastNotifyMs = elapsedMs;
              final bps = elapsedMs > 0 ? (totalBytes * 1000.0 / elapsedMs) : 0.0;
              setActiveTransfer(ActiveTransferProgress(
                fileName: safeName,
                direction: TransferDirection.incoming,
                bytesTransferred: totalBytes,
                totalBytes: expectedTotal,
                bytesPerSecond: bps,
              ));
            }
          }
          await raf.flush();
          completed = expectedTotal <= 0 || totalBytes >= expectedTotal;
        } finally {
          sw.stop();
          await raf.close();
          if (!completed) {
            try {
              if (await outFile.exists()) {
                await outFile.delete();
              }
            } catch (_) {}
          }
          setActiveTransfer(null);
        }

        if (!completed) {
          req.response.statusCode = 499;
          await _sendJson(req, {'ok': false, 'aborted': true});
          return;
        }

        final item = TransferItem(
          id: '${DateTime.now().microsecondsSinceEpoch}_in',
          name: p.basename(targetPath),
          path: targetPath,
          sizeBytes: totalBytes,
          mimeType: lookupMimeType(targetPath) ?? 'application/octet-stream',
          direction: TransferDirection.incoming,
          createdAt: DateTime.now(),
        );
        _files.insert(0, item);
        _broadcastState();
        onStateChanged?.call();

        await _sendJson(req, {'ok': true, 'file': item.toJson()});
        return;
      }

      if (path == '/api/clipboard' && req.method == 'GET') {
        await _sendJson(req, _clipboard.map((e) => e.toJson()).toList());
        return;
      }

      if (path == '/api/clipboard' && req.method == 'POST') {
        final body = await utf8.decoder.bind(req).join();
        final data = jsonDecode(body) as Map<String, dynamic>;
        final text = (data['text'] ?? '').toString();
        addClipboard(text, ClipboardSource.browser);
        await _sendJson(req, {'ok': true});
        return;
      }

      req.response.statusCode = HttpStatus.notFound;
      await req.response.close();
    } catch (e) {
      try {
        req.response.statusCode = HttpStatus.internalServerError;
        req.response.headers.contentType = ContentType.json;
        req.response.write(jsonEncode({'ok': false, 'error': e.toString()}));
        await req.response.close();
      } catch (_) {}
    }
  }

  /// Saves directly to the app's Documents root so iOS Files app shows them
  /// immediately inside "On My iPhone › Portline". Falls back to temp dir if
  /// Documents is unavailable (e.g., restricted container environments).
  Future<Directory> _receivedDirectory() async {
    try {
      final base = await getApplicationDocumentsDirectory();
      if (!await base.exists()) {
        await base.create(recursive: true);
      }
      return base;
    } catch (_) {
      final tmp = await getTemporaryDirectory();
      if (!await tmp.exists()) {
        await tmp.create(recursive: true);
      }
      return tmp;
    }
  }

  String _encodedState() {
    return jsonEncode({
      'lang': AppStrings.resolveLanguageCode(_settings.languageCode),
      'deviceName': _settings.deviceName,
      'cameraLive': _cameraService?.isLive ?? false,
      'cameraFlash': _cameraService?.flashOn ?? false,
      'cameraFront': _cameraService?.isFrontCamera ?? false,
      'files': _files.map((e) => e.toJson()).toList(),
      'clipboard': _clipboard.map((e) => e.toJson()).toList(),
    });
  }

  void _broadcastState() {
    if (_sockets.isEmpty) return;
    final payload = _encodedState();
    for (final socket in _sockets.toList()) {
      try {
        socket.add(payload);
      } catch (_) {
        _sockets.remove(socket);
      }
    }
  }

  Future<void> _resolveClientHostname(
    WebSocket socket,
    InternetAddress addr,
  ) async {
    try {
      final rev = await addr.reverse().timeout(const Duration(seconds: 2));
      var host = rev.host.trim();
      if (host.isEmpty || host == addr.address) return;
      for (final suffix in const ['.local', '.lan', '.home', '.localdomain']) {
        if (host.toLowerCase().endsWith(suffix)) {
          host = host.substring(0, host.length - suffix.length);
          break;
        }
      }
      if (host.isNotEmpty &&
          _sockets.contains(socket) &&
          _socketCustomName[socket] != true) {
        _socketPcNames[socket] = host;
        onStateChanged?.call();
      }
    } catch (_) {}
  }

  Future<void> _sendJson(HttpRequest req, Object data) async {
    req.response.headers.contentType = ContentType.json;
    req.response.write(jsonEncode(data));
    await req.response.close();
  }
}
