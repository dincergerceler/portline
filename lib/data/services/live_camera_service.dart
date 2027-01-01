import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:record/record.dart';

/// Streams smooth live video (via a single persistent background Isolate)
/// and 24 kHz PCM live audio directly from the iPhone camera/microphone.
class LiveCameraService extends ChangeNotifier {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;

  final AudioRecorder _audioRecorder = AudioRecorder();
  StreamSubscription<Uint8List>? _audioSub;

  // Single persistent worker isolate so JPEG encoding NEVER blocks the UI thread
  // and never pays Isolate spawn overhead per frame.
  Isolate? _workerIsolate;
  ReceivePort? _workerReceivePort;
  SendPort? _workerSendPort;
  StreamSubscription<dynamic>? _workerSub;

  final StreamController<Uint8List> _frameController =
      StreamController<Uint8List>.broadcast();
  final StreamController<Uint8List> _audioController =
      StreamController<Uint8List>.broadcast();

  Uint8List? _latestFrame;
  bool _isLive = false;
  bool _isInitializing = false;
  bool _audioEnabled = true;
  bool _flashOn = false;
  bool _encodingFrame = false;
  int _callbackCount = 0;
  int _encodedFrameCount = 0;
  String _lastFrameInfo = 'none';
  DateTime _lastFrameTime = DateTime.fromMillisecondsSinceEpoch(0);
  String? _error;

  CameraController? get controller => _controller;
  bool get isLive => _isLive;
  bool get isInitializing => _isInitializing;
  bool get audioEnabled => _audioEnabled;
  bool get flashOn => _flashOn;
  bool get isFrontCamera =>
      _cameras.isNotEmpty &&
      _cameras[_cameraIndex].lensDirection == CameraLensDirection.front;
  String? get error => _error;
  Uint8List? get latestFrame => _latestFrame;
  int get callbackCount => _callbackCount;
  int get encodedFrameCount => _encodedFrameCount;
  String get lastFrameInfo => _lastFrameInfo;
  Stream<Uint8List> get frameStream => _frameController.stream;
  Stream<Uint8List> get audioStream => _audioController.stream;

  bool get isSupportedPlatform => Platform.isIOS || Platform.isAndroid;

  Future<void> _ensureWorker() async {
    if (_workerIsolate != null && _workerSendPort != null) return;
    final rp = ReceivePort();
    _workerReceivePort = rp;
    final ready = Completer<SendPort>();

    _workerSub = rp.listen((message) {
      if (message is SendPort) {
        if (!ready.isCompleted) ready.complete(message);
      } else if (message is Uint8List) {
        if (_isLive) {
          _latestFrame = message;
          _encodedFrameCount++;
          if (!_frameController.isClosed) {
            _frameController.add(message);
          }
        }
        _encodingFrame = false;
      } else {
        _encodingFrame = false;
      }
    });

    _workerIsolate = await Isolate.spawn(_jpegWorkerEntry, rp.sendPort);
    _workerSendPort = await ready.future;
  }

  Future<void> _stopWorker() async {
    await _workerSub?.cancel();
    _workerSub = null;
    _workerReceivePort?.close();
    _workerReceivePort = null;
    _workerSendPort = null;
    _workerIsolate?.kill(priority: Isolate.immediate);
    _workerIsolate = null;
    _encodingFrame = false;
  }

  Future<void> startLive({bool? withAudio}) async {
    if (!isSupportedPlatform || _isInitializing) return;
    if (withAudio != null) _audioEnabled = withAudio;

    _isInitializing = true;
    _error = null;
    notifyListeners();

    try {
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      if (_cameras.isEmpty) {
        _error = 'No camera available on this device.';
        return;
      }
      if (_cameraIndex >= _cameras.length) _cameraIndex = 0;

      _callbackCount = 0;
      _encodedFrameCount = 0;
      _lastFrameInfo = 'starting';
      _isLive = true;

      await _ensureWorker();

      // Start audio BEFORE camera so iOS AVAudioSession never interrupts AVCaptureSession.
      if (_audioEnabled) {
        await _startAudioStream();
      }
      await _startCameraController(_cameras[_cameraIndex]);
    } catch (e) {
      _error = e.toString();
      await stopLive();
    } finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> _startCameraController(CameraDescription desc) async {
    await _disposeCameraController();

    final ctrl = CameraController(
      desc,
      ResolutionPreset.medium, // Crisp & ultra-smooth 20-25 FPS with zero lag
      enableAudio: false,
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );
    await ctrl.initialize();
    // Explicitly disable auto-flash so taking a photo never flashes the screen white!
    try {
      await ctrl.setFlashMode(FlashMode.off);
    } catch (_) {}

    _controller = ctrl;
    _flashOn = false;

    await ctrl.startImageStream(_onCameraImage);
  }

  void _onCameraImage(CameraImage image) {
    _callbackCount++;
    if (!_isLive || _encodingFrame || _workerSendPort == null) return;

    // Smooth ~22 FPS cap (every ~45ms)
    final now = DateTime.now();
    if (now.difference(_lastFrameTime).inMilliseconds < 45) return;
    _lastFrameTime = now;
    _encodingFrame = true;

    final width = image.width;
    final height = image.height;
    _lastFrameInfo = '${width}x$height p=${image.planes.length}';

    // On iOS, camera_avfoundation streams landscape sensor buffers; rotate to
    // upright portrait when sensor is wider than tall.
    final rotateDeg = (Platform.isIOS && width > height)
        ? (isFrontCamera ? 270 : 90)
        : 0;

    if (image.planes.length == 1) {
      final plane = image.planes.first;
      _workerSendPort!.send(<String, Object>{
        'kind': 'bgra',
        'bytes': Uint8List.fromList(plane.bytes),
        'width': width,
        'height': height,
        'rowStride': plane.bytesPerRow,
        'rotate': rotateDeg,
      });
    } else if (image.planes.length == 2) {
      _workerSendPort!.send(<String, Object>{
        'kind': 'nv12',
        'y': Uint8List.fromList(image.planes[0].bytes),
        'uv': Uint8List.fromList(image.planes[1].bytes),
        'width': width,
        'height': height,
        'yStride': image.planes[0].bytesPerRow,
        'uvStride': image.planes[1].bytesPerRow,
        'rotate': rotateDeg,
      });
    } else if (image.planes.length >= 3) {
      _workerSendPort!.send(<String, Object>{
        'kind': 'yuv420',
        'y': Uint8List.fromList(image.planes[0].bytes),
        'u': Uint8List.fromList(image.planes[1].bytes),
        'v': Uint8List.fromList(image.planes[2].bytes),
        'width': width,
        'height': height,
        'yStride': image.planes[0].bytesPerRow,
        'uvStride': image.planes[1].bytesPerRow,
        'uvPixelStride': image.planes[1].bytesPerPixel ?? 1,
        'rotate': rotateDeg,
      });
    } else {
      _encodingFrame = false;
    }
  }

  Future<void> _startAudioStream() async {
    try {
      await _stopAudioStream();
      final hasPerm = await _audioRecorder.hasPermission();
      if (!hasPerm) return;

      final stream = await _audioRecorder.startStream(
        const RecordConfig(
          encoder: AudioEncoder.pcm16bits,
          sampleRate: 24000,
          numChannels: 1,
          echoCancel: true,
          noiseSuppress: true,
        ),
      );
      _audioSub = stream.listen((chunk) {
        if (_isLive && _audioEnabled && !_audioController.isClosed) {
          _audioController.add(chunk);
        }
      });
    } catch (_) {}
  }

  Future<void> _stopAudioStream() async {
    await _audioSub?.cancel();
    _audioSub = null;
    try {
      if (await _audioRecorder.isRecording()) {
        await _audioRecorder.stop();
      }
    } catch (_) {}
  }

  Future<void> setAudioEnabled(bool enabled) async {
    _audioEnabled = enabled;
    if (_isLive) {
      if (enabled) {
        await _startAudioStream();
      } else {
        await _stopAudioStream();
      }
    }
    notifyListeners();
  }

  Future<void> toggleAudio() => setAudioEnabled(!_audioEnabled);

  Future<void> flipCamera() async {
    if (!_isLive || _cameras.length < 2 || _isInitializing) return;
    _isInitializing = true;
    notifyListeners();
    try {
      _cameraIndex = (_cameraIndex + 1) % _cameras.length;
      await _startCameraController(_cameras[_cameraIndex]);
    } catch (_) {} finally {
      _isInitializing = false;
      notifyListeners();
    }
  }

  Future<void> toggleFlash() async {
    final ctrl = _controller;
    if (ctrl == null || !_isLive || isFrontCamera) return;
    try {
      _flashOn = !_flashOn;
      await ctrl.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
      notifyListeners();
    } catch (_) {
      _flashOn = false;
      notifyListeners();
    }
  }

  /// Captures a high-resolution photo cleanly with FlashMode.off (no white screen flash)
  /// unless the user manually turned the torch ON.
  Future<File?> captureHighResPhoto() async {
    final ctrl = _controller;
    if (ctrl == null || !_isLive) return null;
    try {
      if (!_flashOn) {
        try {
          await ctrl.setFlashMode(FlashMode.off);
        } catch (_) {}
      }
      await ctrl.stopImageStream();
      final xfile = await ctrl.takePicture();
      await ctrl.startImageStream(_onCameraImage);
      return File(xfile.path);
    } catch (_) {
      try {
        if (_isLive && _controller != null) {
          await _controller!.startImageStream(_onCameraImage);
        }
      } catch (_) {}
      return null;
    }
  }

  Future<void> stopLive() async {
    _isLive = false;
    _flashOn = false;
    _latestFrame = null;
    await _stopAudioStream();
    await _disposeCameraController();
    await _stopWorker();
    notifyListeners();
  }

  Future<void> _disposeCameraController() async {
    final ctrl = _controller;
    _controller = null;
    if (ctrl != null) {
      try {
        if (ctrl.value.isStreamingImages) {
          await ctrl.stopImageStream();
        }
      } catch (_) {}
      try {
        await ctrl.dispose();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    stopLive();
    _audioRecorder.dispose();
    _frameController.close();
    _audioController.close();
    super.dispose();
  }
}

void _jpegWorkerEntry(SendPort mainPort) {
  final workerPort = ReceivePort();
  mainPort.send(workerPort.sendPort);

  workerPort.listen((msg) {
    if (msg is! Map<String, Object>) {
      mainPort.send(null);
      return;
    }
    final kind = msg['kind'] as String;
    final width = msg['width'] as int;
    final height = msg['height'] as int;
    final rotate = (msg['rotate'] as int?) ?? 0;

    Uint8List? jpeg;
    if (kind == 'bgra') {
      jpeg = encodeBgraToJpeg(
        msg['bytes'] as Uint8List,
        width,
        height,
        msg['rowStride'] as int,
        rotateDegrees: rotate,
      );
    } else if (kind == 'nv12') {
      jpeg = encodeNv12ToJpeg(
        msg['y'] as Uint8List,
        msg['uv'] as Uint8List,
        width,
        height,
        msg['yStride'] as int,
        msg['uvStride'] as int,
        rotateDegrees: rotate,
      );
    } else if (kind == 'yuv420') {
      jpeg = _encodeYuv420ToJpeg(
        msg['y'] as Uint8List,
        msg['u'] as Uint8List,
        msg['v'] as Uint8List,
        width,
        height,
        msg['yStride'] as int,
        msg['uvStride'] as int,
        msg['uvPixelStride'] as int,
        rotateDegrees: rotate,
      );
    }
    mainPort.send(jpeg);
  });
}

Uint8List? encodeBgraToJpeg(
  Uint8List bytes,
  int width,
  int height,
  int bytesPerRow, {
  int rotateDegrees = 0,
}) {
  try {
    final step = width > 960 ? 2 : 1;
    final outW = width ~/ step;
    final outH = height ~/ step;
    var out = img.Image(width: outW, height: outH);
    for (var oy = 0; oy < outH; oy++) {
      final rowOffset = (oy * step) * bytesPerRow;
      for (var ox = 0; ox < outW; ox++) {
        final idx = rowOffset + ((ox * step) << 2);
        if (idx + 2 >= bytes.length) break;
        out.setPixelRgb(ox, oy, bytes[idx + 2], bytes[idx + 1], bytes[idx]);
      }
    }
    if (rotateDegrees != 0) {
      out = img.copyRotate(out, angle: rotateDegrees);
    }
    return Uint8List.fromList(img.encodeJpg(out, quality: 78));
  } catch (_) {
    return null;
  }
}

Uint8List? encodeNv12ToJpeg(
  Uint8List yPlane,
  Uint8List uvPlane,
  int width,
  int height,
  int yRowStride,
  int uvRowStride, {
  int rotateDegrees = 0,
}) {
  try {
    final step = width > 960 ? 2 : 1;
    final outW = width ~/ step;
    final outH = height ~/ step;
    var out = img.Image(width: outW, height: outH);
    for (var oy = 0; oy < outH; oy++) {
      final sy = oy * step;
      final yRow = sy * yRowStride;
      final uvRow = (sy >> 1) * uvRowStride;
      for (var ox = 0; ox < outW; ox++) {
        final sx = ox * step;
        final yIdx = yRow + sx;
        final uvIdx = uvRow + ((sx >> 1) << 1);
        if (yIdx >= yPlane.length || uvIdx + 1 >= uvPlane.length) break;
        final yp = yPlane[yIdx];
        final up = uvPlane[uvIdx];
        final vp = uvPlane[uvIdx + 1];
        final r = (yp + 1.402 * (vp - 128)).round().clamp(0, 255);
        final g = (yp - 0.344136 * (up - 128) - 0.714136 * (vp - 128))
            .round()
            .clamp(0, 255);
        final b = (yp + 1.772 * (up - 128)).round().clamp(0, 255);
        out.setPixelRgb(ox, oy, r, g, b);
      }
    }
    if (rotateDegrees != 0) {
      out = img.copyRotate(out, angle: rotateDegrees);
    }
    return Uint8List.fromList(img.encodeJpg(out, quality: 78));
  } catch (_) {
    return null;
  }
}

Uint8List? _encodeYuv420ToJpeg(
  Uint8List yPlane,
  Uint8List uPlane,
  Uint8List vPlane,
  int width,
  int height,
  int yRowStride,
  int uvRowStride,
  int uvPixelStride, {
  int rotateDegrees = 0,
}) {
  try {
    var out = img.Image(width: width, height: height);
    for (var y = 0; y < height; y++) {
      final uvRow = (y >> 1) * uvRowStride;
      final yRow = y * yRowStride;
      for (var x = 0; x < width; x++) {
        final uvIndex = uvRow + (x >> 1) * uvPixelStride;
        final yp = yPlane[yRow + x];
        final up = uPlane[uvIndex];
        final vp = vPlane[uvIndex];
        final r = (yp + 1.402 * (vp - 128)).round().clamp(0, 255);
        final g = (yp - 0.344136 * (up - 128) - 0.714136 * (vp - 128))
            .round()
            .clamp(0, 255);
        final b = (yp + 1.772 * (up - 128)).round().clamp(0, 255);
        out.setPixelRgb(x, y, r, g, b);
      }
    }
    if (rotateDegrees != 0) {
      out = img.copyRotate(out, angle: rotateDegrees);
    }
    return Uint8List.fromList(img.encodeJpg(out, quality: 78));
  } catch (_) {
    return null;
  }
}
