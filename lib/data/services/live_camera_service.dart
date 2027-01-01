import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:record/record.dart';

/// Streams high-quality HD (720p) JPEG video frames and 24 kHz PCM live audio
/// directly from the iPhone camera/microphone to the embedded local HTTP server.
class LiveCameraService extends ChangeNotifier {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;

  final AudioRecorder _audioRecorder = AudioRecorder();
  StreamSubscription<Uint8List>? _audioSub;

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
  Stream<Uint8List> get frameStream => _frameController.stream;
  Stream<Uint8List> get audioStream => _audioController.stream;

  bool get isSupportedPlatform => Platform.isIOS || Platform.isAndroid;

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

      await _startCameraController(_cameras[_cameraIndex]);
      _isLive = true;
      if (_audioEnabled) {
        await _startAudioStream();
      }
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
      ResolutionPreset.high, // 1280x720 crisp HD
      enableAudio: false, // Audio is streamed separately via PCM AudioRecorder
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );
    await ctrl.initialize();
    _controller = ctrl;
    _flashOn = false;

    await ctrl.startImageStream(_onCameraImage);
  }

  void _onCameraImage(CameraImage image) {
    if (!_isLive || _encodingFrame) return;

    // Target smooth ~16 FPS (every ~60ms) for crisp HD quality without overheating
    final now = DateTime.now();
    if (now.difference(_lastFrameTime).inMilliseconds < 60) return;
    _lastFrameTime = now;
    _encodingFrame = true;

    final width = image.width;
    final height = image.height;

    if (image.planes.length == 1) {
      final plane = image.planes.first;
      final bytes = Uint8List.fromList(plane.bytes);
      final bytesPerRow = plane.bytesPerRow;

      Isolate.run(
        () => encodeBgraToJpeg(bytes, width, height, bytesPerRow),
      ).then((jpeg) {
        if (jpeg != null && _isLive) {
          _latestFrame = jpeg;
          if (!_frameController.isClosed) {
            _frameController.add(jpeg);
          }
        }
      }).whenComplete(() {
        _encodingFrame = false;
      });
    } else if (image.planes.length == 2) {
      // iOS NV12 (Y plane + interleaved UV plane)
      final yBytes = Uint8List.fromList(image.planes[0].bytes);
      final uvBytes = Uint8List.fromList(image.planes[1].bytes);
      final yRowStride = image.planes[0].bytesPerRow;
      final uvRowStride = image.planes[1].bytesPerRow;

      Isolate.run(
        () => encodeNv12ToJpeg(
          yBytes,
          uvBytes,
          width,
          height,
          yRowStride,
          uvRowStride,
        ),
      ).then((jpeg) {
        if (jpeg != null && _isLive) {
          _latestFrame = jpeg;
          if (!_frameController.isClosed) {
            _frameController.add(jpeg);
          }
        }
      }).whenComplete(() {
        _encodingFrame = false;
      });
    } else if (image.planes.length >= 3) {
      final yBytes = Uint8List.fromList(image.planes[0].bytes);
      final uBytes = Uint8List.fromList(image.planes[1].bytes);
      final vBytes = Uint8List.fromList(image.planes[2].bytes);
      final yRowStride = image.planes[0].bytesPerRow;
      final uvRowStride = image.planes[1].bytesPerRow;
      final uvPixelStride = image.planes[1].bytesPerPixel ?? 1;

      Isolate.run(
        () => _encodeYuv420ToJpeg(
          yBytes,
          uBytes,
          vBytes,
          width,
          height,
          yRowStride,
          uvRowStride,
          uvPixelStride,
        ),
      ).then((jpeg) {
        if (jpeg != null && _isLive) {
          _latestFrame = jpeg;
          if (!_frameController.isClosed) {
            _frameController.add(jpeg);
          }
        }
      }).whenComplete(() {
        _encodingFrame = false;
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

  /// Captures a full-resolution photo from the active camera without stopping live view.
  Future<File?> captureHighResPhoto() async {
    final ctrl = _controller;
    if (ctrl == null || !_isLive) return null;
    try {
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

Uint8List? encodeBgraToJpeg(
  Uint8List bytes,
  int width,
  int height,
  int bytesPerRow,
) {
  try {
    final out = img.Image(width: width, height: height);
    for (var y = 0; y < height; y++) {
      final rowOffset = y * bytesPerRow;
      for (var x = 0; x < width; x++) {
        final idx = rowOffset + (x << 2);
        if (idx + 2 >= bytes.length) break;
        final b = bytes[idx];
        final g = bytes[idx + 1];
        final r = bytes[idx + 2];
        out.setPixelRgb(x, y, r, g, b);
      }
    }
    return Uint8List.fromList(img.encodeJpg(out, quality: 82));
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
  int uvRowStride,
) {
  try {
    final out = img.Image(width: width, height: height);
    for (var y = 0; y < height; y++) {
      final yRow = y * yRowStride;
      final uvRow = (y >> 1) * uvRowStride;
      for (var x = 0; x < width; x++) {
        final yIdx = yRow + x;
        final uvIdx = uvRow + ((x >> 1) << 1);
        if (yIdx >= yPlane.length || uvIdx + 1 >= uvPlane.length) break;
        final yp = yPlane[yIdx];
        final up = uvPlane[uvIdx];
        final vp = uvPlane[uvIdx + 1];
        final r = (yp + 1.402 * (vp - 128)).round().clamp(0, 255);
        final g = (yp - 0.344136 * (up - 128) - 0.714136 * (vp - 128))
            .round()
            .clamp(0, 255);
        final b = (yp + 1.772 * (up - 128)).round().clamp(0, 255);
        out.setPixelRgb(x, y, r, g, b);
      }
    }
    return Uint8List.fromList(img.encodeJpg(out, quality: 82));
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
  int uvPixelStride,
) {
  try {
    final out = img.Image(width: width, height: height);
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
    return Uint8List.fromList(img.encodeJpg(out, quality: 84));
  } catch (_) {
    return null;
  }
}
