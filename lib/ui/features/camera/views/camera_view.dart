import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';
import '../../../core/widgets/surface_card.dart';
import '../../home/view_models/portline_view_model.dart';

class CameraView extends StatefulWidget {
  const CameraView({
    super.key,
    required this.viewModel,
    required this.strings,
  });

  final PortlineViewModel viewModel;
  final AppStrings strings;

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  bool _pocketDimMode = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final viewModel = widget.viewModel;
    final strings = widget.strings;
    final cam = viewModel.cameraService;

    return ListenableBuilder(
      listenable: cam,
      builder: (context, _) {
        final isLive = cam.isLive;
        final ctrl = cam.controller;

        if (!isLive && _pocketDimMode) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _pocketDimMode = false);
          });
        }

        if (isLive && _pocketDimMode) {
          return GestureDetector(
            onDoubleTap: () => setState(() => _pocketDimMode = false),
            child: Container(
              color: Colors.black,
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.only(bottom: 36),
              child: Text(
                strings.isTr
                    ? 'Yayın devam ediyor • Açmak için çift dokun'
                    : 'Streaming active • Double tap to wake',
                style: const TextStyle(
                  color: Color(0xFF2C2C2E),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
          children: [
            // Live PC Webcam Viewer (appears automatically when PC shares its camera)
            if (viewModel.isPcCameraLive) ...[
              _PcCameraViewerCard(
                viewModel: viewModel,
                strings: strings,
              ),
              const SizedBox(height: 16),
            ],
            if (!isLive) ...[
              SurfaceCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 30,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.border),
                      ),
                      child: Icon(
                        CupertinoIcons.videocam_fill,
                        size: 30,
                        color: c.accent,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.cameraIdleTitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.cameraIdleSub,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: c.inkSecondary,
                      ),
                    ),
                    if (cam.error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        cam.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: c.statusOffline),
                      ),
                    ],
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: c.canvas,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            cam.audioEnabled
                                ? CupertinoIcons.mic_fill
                                : CupertinoIcons.mic_off,
                            size: 18,
                            color: cam.audioEnabled ? c.accent : c.inkSecondary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              strings.cameraMicLabel,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: c.ink,
                              ),
                            ),
                          ),
                          CupertinoSwitch(
                            value: cam.audioEnabled,
                            activeTrackColor: c.statusOnline,
                            onChanged: (v) => cam.setAudioEnabled(v),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: cam.isInitializing
                            ? null
                            : () => viewModel.startLiveCamera(),
                        style: FilledButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: cam.isInitializing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(CupertinoIcons.play_fill, size: 17),
                        label: Text(
                          strings.cameraStart,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              // Live HD Camera Preview Container
              Container(
                decoration: BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    if (ctrl != null && ctrl.value.isInitialized)
                      AspectRatio(
                        aspectRatio: 1 / ctrl.value.aspectRatio,
                        child: CameraPreview(ctrl),
                      )
                    else
                      const SizedBox(
                        height: 360,
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                    // Top Live Badge Overlay
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC000000),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFF3B30),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Text(
                                  'LIVE • HD',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xCC000000),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  cam.audioEnabled
                                      ? CupertinoIcons.mic_fill
                                      : CupertinoIcons.mic_off,
                                  size: 13,
                                  color: cam.audioEnabled
                                      ? const Color(0xFF34C759)
                                      : Colors.white70,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  cam.audioEnabled
                                      ? strings.cameraMicOn
                                      : strings.cameraMicOff,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Live Controls Card
              SurfaceCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _CamControlButton(
                            icon: cam.audioEnabled
                                ? CupertinoIcons.mic_fill
                                : CupertinoIcons.mic_off,
                            label: cam.audioEnabled
                                ? strings.cameraMicOn
                                : strings.cameraMicOff,
                            active: cam.audioEnabled,
                            onTap: cam.toggleAudio,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CamControlButton(
                            icon: CupertinoIcons.camera_rotate,
                            label: strings.cameraFlip,
                            onTap: cam.flipCamera,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CamControlButton(
                            icon: cam.flashOn
                                ? CupertinoIcons.bolt_fill
                                : CupertinoIcons.bolt_slash,
                            label: strings.cameraFlash,
                            active: cam.flashOn,
                            onTap: cam.toggleFlash,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CamControlButton(
                            icon: CupertinoIcons.camera_fill,
                            label: strings.cameraSnap,
                            onTap: () async {
                              final ok =
                                  await viewModel.captureAndShareLivePhoto();
                              if (!context.mounted) return;
                              if (ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(strings.cameraSnapSent),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() => _pocketDimMode = true),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.ink,
                          side: BorderSide(color: c.border),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const Icon(CupertinoIcons.moon_fill, size: 15),
                        label: Text(
                          strings.isTr
                              ? 'Ekranı Karart (Kesintisiz Yayın)'
                              : 'Black Screen Mode (Keep Streaming)',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: cam.stopLive,
                        style: FilledButton.styleFrom(
                          backgroundColor: c.statusOffline,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(11),
                          ),
                        ),
                        icon: const Icon(CupertinoIcons.stop_fill, size: 16),
                        label: Text(
                          strings.cameraStop,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PcCameraViewerCard extends StatelessWidget {
  const _PcCameraViewerCard({
    required this.viewModel,
    required this.strings,
  });

  final PortlineViewModel viewModel;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Color(0xFFFF3B30),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                strings.isTr ? 'Bilgisayar Kamerası (CANLI)' : 'PC Camera (LIVE)',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  final ok = await viewModel.savePcCameraSnapshot();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? strings.savedToGallery
                            : strings.saveToGalleryFailed,
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  visualDensity: VisualDensity.compact,
                ),
                icon: Icon(
                  CupertinoIcons.arrow_down_to_line,
                  size: 15,
                  color: c.accent,
                ),
                label: Text(
                  strings.saveToGallery,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: c.accent,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: viewModel.stopPcCamera,
                tooltip: strings.cameraStop,
                icon: Icon(
                  CupertinoIcons.stop_circle_fill,
                  size: 20,
                  color: c.statusOffline,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              color: Colors.black,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: StreamBuilder<Uint8List>(
                  stream: viewModel.pcFrameStream,
                  initialData: viewModel.latestPcFrame,
                  builder: (context, snapshot) {
                    final bytes = snapshot.data;
                    if (bytes == null || bytes.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }
                    return Image.memory(
                      bytes,
                      gaplessPlayback: true,
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CamControlButton extends StatelessWidget {
  const _CamControlButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: active ? c.accentSoft : c.canvas,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: active ? c.accent : c.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: active ? c.accent : c.ink,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: active ? c.accent : c.inkSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
