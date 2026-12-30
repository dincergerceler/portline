import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../domain/models/transfer_item.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';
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
        // Live Bridge Status Card
        SurfaceCard(
          padding: const EdgeInsets.all(18),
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
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: c.ink,
                    ),
                  ),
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
              const SizedBox(height: 14),
              Text(
                strings.pcOpenHint,
                style: TextStyle(fontSize: 12, color: c.inkSecondary),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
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
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: running ? c.ink : c.inkTertiary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    if (running) ...[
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

        // Primary Actions Row
        Row(
          children: [
            Expanded(
              flex: 5,
              child: _PrimaryActionButton(
                icon: CupertinoIcons.arrow_up_doc,
                label: strings.sendFiles,
                filled: true,
                onTap: () async {
                  await viewModel.pickAndShareFiles();
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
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
                        ok
                            ? strings.copied
                            : (strings.isTr
                                ? 'Cihaz panosu boş'
                                : 'Device clipboard is empty'),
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

        // Shared Files Section
        SectionHeader(
          title: strings.sharedFiles.toUpperCase(),
          trailing: Text(
            '${viewModel.files.length}',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.inkSecondary,
            ),
          ),
        ),

        if (viewModel.files.isEmpty)
          SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
            child: Column(
              children: [
                Icon(
                  CupertinoIcons.tray,
                  size: 28,
                  color: c.inkTertiary,
                ),
                const SizedBox(height: 10),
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
                  onShareOrSave: () => _shareOrSaveFile(context, item),
                  onDelete: () => viewModel.removeFile(item.id),
                );
              },
            ),
          ),
      ],
    );
  }

  Future<void> _shareOrSaveFile(BuildContext context, TransferItem item) async {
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
    final origin = box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : const Rect.fromLTWH(0, 0, 100, 100);

    await Share.shareXFiles(
      [XFile(item.path, mimeType: item.mimeType, name: item.name)],
      sharePositionOrigin: origin,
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
          height: 48,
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
            width: 48,
            height: 48,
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

class _TransferRow extends StatelessWidget {
  const _TransferRow({
    required this.item,
    required this.strings,
    required this.onShareOrSave,
    required this.onDelete,
  });

  final TransferItem item;
  final AppStrings strings;
  final VoidCallback onShareOrSave;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isIncoming = item.direction == TransferDirection.incoming;

    return InkWell(
      onTap: onShareOrSave,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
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
                CupertinoIcons.share,
                size: 18,
                color: isIncoming ? c.accent : c.inkSecondary,
              ),
              tooltip: strings.saveOrShare,
              onPressed: onShareOrSave,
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
    );
  }
}
