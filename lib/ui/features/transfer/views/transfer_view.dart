import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../domain/models/transfer_item.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';
import '../../../core/widgets/laptop_drop_stage.dart';
import '../../../core/widgets/surface_card.dart';
import '../../home/view_models/portline_view_model.dart';

class TransferView extends StatelessWidget {
  const TransferView({
    super.key,
    required this.viewModel,
    required this.strings,
  });

  final PortlineViewModel viewModel;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final running = viewModel.isRunning;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // 1. Live Bridge Status & Address Card
        SurfaceCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: running ? c.statusOnline : c.statusOffline,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    running ? strings.serverReady : strings.serverStopped,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
                  if (running && viewModel.isHotspotMode) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Hotspot',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: c.accent,
                        ),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.surfaceAlt,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${viewModel.connectedClients} ${strings.connectedDevices}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: c.inkSecondary,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: c.canvas,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        running ? viewModel.serverUrl : '—',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: running ? c.ink : c.inkTertiary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (running) ...[
                      _MiniIconButton(
                        icon: CupertinoIcons.refresh,
                        tooltip: strings.reconnect,
                        onTap: () => viewModel.reconnectNow(),
                      ),
                      const SizedBox(width: 6),
                      _MiniIconButton(
                        icon: CupertinoIcons.doc_on_doc,
                        tooltip: strings.copyAddress,
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: viewModel.serverUrl),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(strings.copied),
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      _MiniIconButton(
                        icon: CupertinoIcons.qrcode,
                        tooltip: strings.showQr,
                        onTap: () => _showQrSheet(context),
                      ),
                    ],
                  ],
                ),
              ),
              if (viewModel.settings.pinEnabled && running) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Icon(
                      CupertinoIcons.lock_fill,
                      size: 13,
                      color: c.inkSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${strings.activePin}: ',
                      style: TextStyle(fontSize: 12, color: c.inkSecondary),
                    ),
                    Text(
                      _formatPin(viewModel.settings.pinCode),
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Live Bidirectional Transfer Progress Banner (immediately visible at top)
        if (viewModel.activeTransfer != null) ...[
          _ActiveTransferBanner(
            progress: viewModel.activeTransfer!,
            strings: strings,
          ),
          const SizedBox(height: 14),
        ],

        // 2. Interactive Laptop Hardware Stage — tap screen center to attach & send!
        LaptopDropStage(
          isRunning: running,
          connectedClients: viewModel.connectedClients,
          title: strings.laptopTapTitle,
          subtitle: strings.laptopTapSub,
          onTapScreen: () => _showAttachSheet(context),
        ),

        const SizedBox(height: 16),

        // 3. Compact Action Bar (Paperclip Attach, Send Clipboard, Power)
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _PrimaryActionButton(
                icon: CupertinoIcons.paperclip,
                label: strings.sendFiles,
                filled: true,
                onTap: () => _showAttachSheet(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: _PrimaryActionButton(
                icon: CupertinoIcons.doc_on_clipboard,
                label: strings.sendClipboard,
                filled: false,
                onTap: () async {
                  final ok = await viewModel.sendCurrentClipboard();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        ok ? strings.copied : strings.clipboardEmptyToast,
                      ),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            _PowerToggleButton(
              isRunning: running,
              isBusy: viewModel.isBusy,
              tooltip: running ? strings.stopBridge : strings.startBridge,
              onTap: viewModel.toggleServer,
            ),
          ],
        ),

        const SizedBox(height: 24),

        // 4. Shared Files Section
        SectionHeader(
          title: strings.sharedFiles.toUpperCase(),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (viewModel.files.isNotEmpty) ...[
                GestureDetector(
                  onTap: viewModel.clearFiles,
                  child: Text(
                    strings.clear,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.statusOffline,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Text(
                '${viewModel.files.length}',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: c.inkSecondary,
                ),
              ),
            ],
          ),
        ),

        if (viewModel.files.isEmpty)
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.tray,
                  size: 26,
                  color: c.inkTertiary,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.noFilesTitle,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  strings.noFilesSub,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: c.inkSecondary),
                ),
              ],
            ),
          )
        else
          SurfaceCard(
            padding: EdgeInsets.zero,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: viewModel.files.length,
              separatorBuilder: (_, __) =>
                  Divider(height: 1, thickness: 1, color: c.border),
              itemBuilder: (context, index) {
                final item = viewModel.files[index];
                return _TransferRow(
                  item: item,
                  strings: strings,
                  onPreviewImage: () => _showImagePreview(context, item),
                  onOpenActions: (btnCtx) => _showFileActionsSheet(btnCtx, item),
                  onDelete: () => viewModel.removeFile(item.id),
                );
              },
            ),
          ),
      ],
    );
  }

  /// WhatsApp-style Attachment Bottom Sheet: Photos & Videos, Camera, Documents
  void _showAttachSheet(BuildContext context) {
    final c = context.colors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: c.border),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                strings.attachTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 14),
              _AttachOptionTile(
                icon: CupertinoIcons.photo_on_rectangle,
                title: strings.attachPhotos,
                subtitle: strings.attachPhotosSub,
                accent: true,
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.pickPhotosAndVideos();
                },
              ),
              const SizedBox(height: 10),
              _AttachOptionTile(
                icon: CupertinoIcons.camera,
                title: strings.attachCamera,
                subtitle: strings.attachCameraSub,
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.capturePhoto();
                },
              ),
              const SizedBox(height: 10),
              _AttachOptionTile(
                icon: CupertinoIcons.doc_text_viewfinder,
                title: strings.attachScanPdf,
                subtitle: strings.attachScanPdfSub,
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.scanDocumentToPdf();
                },
              ),
              const SizedBox(height: 10),
              _AttachOptionTile(
                icon: CupertinoIcons.doc_text,
                title: strings.attachDocuments,
                subtitle: strings.attachDocumentsSub,
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await viewModel.pickAndShareFiles();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Action sheet for a received/shared file: Direct Save to Photos + iOS Share Sheet
  void _showFileActionsSheet(BuildContext triggerContext, TransferItem item) {
    final c = triggerContext.colors;
    final isMedia = item.mimeType.startsWith('image/') ||
        item.mimeType.startsWith('video/');

    showModalBottomSheet<void>(
      context: triggerContext,
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: c.border),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: c.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.formattedSize,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: c.inkSecondary,
                ),
              ),
              const SizedBox(height: 16),
              if (isMedia) ...[
                _AttachOptionTile(
                  icon: CupertinoIcons.arrow_down_to_line,
                  title: strings.saveToGallery,
                  subtitle: strings.saveToGallerySub,
                  accent: true,
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    final ok = await viewModel.saveMediaToGallery(item);
                    if (!triggerContext.mounted) return;
                    ScaffoldMessenger.of(triggerContext).showSnackBar(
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
                ),
                const SizedBox(height: 10),
              ],
              _AttachOptionTile(
                icon: CupertinoIcons.share,
                title: strings.shareOrSaveFiles,
                subtitle: strings.shareOrSaveFilesSub,
                accent: !isMedia,
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await _shareFileNative(triggerContext, item);
                },
              ),
              if (item.direction == TransferDirection.incoming) ...[
                const SizedBox(height: 10),
                _AttachOptionTile(
                  icon: CupertinoIcons.folder,
                  title: strings.openPortlineFolder,
                  subtitle: strings.openPortlineFolderSub,
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    await viewModel.openReceivedFolder();
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _shareFileNative(BuildContext context, TransferItem item) async {
    final file = File(item.path);
    if (!await file.exists()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.fileNotFound),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    final box = context.findRenderObject() as RenderBox?;
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : const Rect.fromLTWH(0, 0, 100, 100);

    await Share.shareXFiles(
      [XFile(item.path)],
      sharePositionOrigin: origin,
    );
  }

  void _showImagePreview(BuildContext context, TransferItem item) {
    final file = File(item.path);
    if (!file.existsSync()) return;
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const Icon(
                        CupertinoIcons.xmark_circle_fill,
                        color: Colors.white70,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: Center(
                    child: Image.file(file, fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatPin(String pin) {
    if (pin.length == 6) return '${pin.substring(0, 3)} ${pin.substring(3)}';
    return pin;
  }

  void _showQrSheet(BuildContext context) {
    final c = context.colors;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: c.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  strings.showQr,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.qrSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: c.inkSecondary),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.border),
                  ),
                  child: QrImageView(
                    data: viewModel.serverUrl,
                    version: QrVersions.auto,
                    size: 196,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFF171614),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFF171614),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  viewModel.serverUrl,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: c.surfaceAlt,
                      foregroundColor: c.ink,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(strings.close),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AttachOptionTile extends StatelessWidget {
  const _AttachOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.accent = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.canvas,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent ? c.accentSoft : c.surfaceAlt,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: accent ? c.accent : c.ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: c.inkSecondary),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_right,
                size: 15,
                color: c.inkTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniIconButton extends StatelessWidget {
  const _MiniIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: c.border),
          ),
          child: Icon(icon, size: 16, color: c.ink),
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.icon,
    required this.label,
    required this.filled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: filled ? c.accent : c.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: filled ? null : Border.all(color: c.border),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: filled ? Colors.white : c.ink,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: filled ? Colors.white : c.ink,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PowerToggleButton extends StatelessWidget {
  const _PowerToggleButton({
    required this.isRunning,
    required this.isBusy,
    required this.tooltip,
    required this.onTap,
  });

  final bool isRunning;
  final bool isBusy;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isBusy ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border),
            ),
            child: Center(
              child: isBusy
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: c.ink,
                      ),
                    )
                  : Icon(
                      CupertinoIcons.power,
                      size: 18,
                      color: isRunning ? c.statusOnline : c.statusOffline,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveTransferBanner extends StatelessWidget {
  const _ActiveTransferBanner({
    required this.progress,
    required this.strings,
  });

  final dynamic progress;
  final AppStrings strings;

  String _formatEta(int totalSeconds, bool isTr) {
    final h = totalSeconds ~/ 3600;
    final m = (totalSeconds % 3600) ~/ 60;
    final s = totalSeconds % 60;
    if (h > 0) {
      return isTr ? '$h sa $m dk $s sn' : '${h}h ${m}m ${s}s';
    }
    if (m > 0) {
      return isTr ? '$m dk $s sn' : '${m}m ${s}s';
    }
    return isTr ? '$s sn' : '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isIncoming = progress.direction == TransferDirection.incoming;
    final isPreparing = progress.isPreparing as bool;
    final eta = progress.etaSeconds as int?;
    final etaText = eta != null && eta > 0
        ? ' • ${_formatEta(eta, strings.isTr)}'
        : '';
    final dirLabel = isIncoming
        ? (strings.isTr ? 'PC → iPhone' : 'PC → iPhone')
        : (strings.isTr ? 'iPhone → PC' : 'iPhone → PC');
    final rightMetric = isPreparing
        ? (strings.isTr
            ? 'Hazırlanıyor ${progress.bytesTransferred}/${progress.totalBytes}'
            : 'Preparing ${progress.bytesTransferred}/${progress.totalBytes}')
        : '${progress.percent}% • ${progress.formattedSpeed}$etaText';

    return SurfaceCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isIncoming
                    ? CupertinoIcons.arrow_down_circle_fill
                    : CupertinoIcons.arrow_up_circle_fill,
                size: 18,
                color: c.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '$dirLabel • ${progress.fileName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: c.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            rightMetric,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: c.accent,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (progress.totalBytes as int) > 0
                  ? (progress.fraction as double)
                  : null,
              minHeight: 5,
              backgroundColor: c.surfaceAlt,
              valueColor: AlwaysStoppedAnimation<Color>(c.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferRow extends StatelessWidget {
  const _TransferRow({
    required this.item,
    required this.strings,
    required this.onPreviewImage,
    required this.onOpenActions,
    required this.onDelete,
  });

  final TransferItem item;
  final AppStrings strings;
  final VoidCallback onPreviewImage;
  final ValueChanged<BuildContext> onOpenActions;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isIncoming = item.direction == TransferDirection.incoming;
    final isImage = item.mimeType.startsWith('image/');
    final localFile = File(item.path);
    final hasImageThumb = isImage && localFile.existsSync();

    return Builder(
      builder: (rowCtx) => InkWell(
        onTap: () => onOpenActions(rowCtx),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              if (hasImageThumb)
                GestureDetector(
                  onTap: onPreviewImage,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.file(
                      localFile,
                      width: 44,
                      height: 44,
                      cacheWidth: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else
                Container(
                  width: 44,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isIncoming ? c.accentSoft : c.surfaceAlt,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.extension.length > 4
                        ? item.extension.substring(0, 4)
                        : item.extension,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: isIncoming ? c.accent : c.ink,
                    ),
                  ),
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.formattedSize}  •  ${isIncoming ? strings.incoming : strings.outgoing}',
                      style: TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11.5,
                        color: c.inkSecondary,
                      ),
                    ),
                    if (isIncoming) ...[
                      const SizedBox(height: 2),
                      Text(
                        strings.savedFolderHint,
                        style: TextStyle(
                          fontSize: 11,
                          color: c.inkTertiary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  isIncoming
                      ? CupertinoIcons.arrow_down_circle
                      : CupertinoIcons.share,
                  size: 19,
                  color: isIncoming ? c.accent : c.inkSecondary,
                ),
                tooltip: strings.saveOrShare,
                onPressed: () => onOpenActions(rowCtx),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                icon: Icon(CupertinoIcons.xmark, size: 16, color: c.inkTertiary),
                onPressed: onDelete,
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
