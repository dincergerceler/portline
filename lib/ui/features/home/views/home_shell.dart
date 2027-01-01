import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';
import '../../camera/views/camera_view.dart';
import '../../clipboard/views/clipboard_view.dart';
import '../../settings/views/settings_view.dart';
import '../../transfer/views/transfer_view.dart';
import '../view_models/portline_view_model.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.viewModel});

  final PortlineViewModel viewModel;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final c = context.colors;
        final strings = AppStrings(widget.viewModel.settings.languageCode);

        final titles = [
          strings.appTitle,
          strings.navCamera,
          strings.navClipboard,
          strings.navSettings,
        ];

        final pages = [
          TransferView(viewModel: widget.viewModel, strings: strings),
          CameraView(viewModel: widget.viewModel, strings: strings),
          ClipboardView(viewModel: widget.viewModel, strings: strings),
          SettingsView(viewModel: widget.viewModel, strings: strings),
        ];

        final pcName = widget.viewModel.connectedPcName;

        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 62,
            title: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Row(
                  children: [
                    if (_index == 0) ...[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: c.border, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 11),
                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 23,
                            letterSpacing: -0.9,
                            height: 1.0,
                            color: c.ink,
                          ),
                          children: [
                            const TextSpan(
                              text: 'Port',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            TextSpan(
                              text: 'line',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: c.accent,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else
                      Text(
                        titles[_index],
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: c.ink,
                        ),
                      ),
                    const Spacer(),
                    if (_index == 0)
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: pcName != null ? c.accentSoft : c.surfaceAlt,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: pcName != null
                                  ? c.accent.withValues(alpha: 0.25)
                                  : c.border,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                pcName != null
                                    ? CupertinoIcons.desktopcomputer
                                    : CupertinoIcons.device_phone_portrait,
                                size: 13,
                                color:
                                    pcName != null ? c.accent : c.inkSecondary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  pcName ?? widget.viewModel.settings.deviceName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        pcName != null ? c.accent : c.inkSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: c.border),
            ),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: IndexedStack(index: _index, children: pages),
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: c.surface,
              border: Border(top: BorderSide(color: c.border, width: 1)),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: SizedBox(
                    height: 60,
                    child: Row(
                      children: [
                        _NavTab(
                          icon: CupertinoIcons.arrow_up_arrow_down,
                          label: strings.navTransfer,
                          selected: _index == 0,
                          onTap: () => setState(() => _index = 0),
                        ),
                        _NavTab(
                          icon: CupertinoIcons.videocam,
                          label: strings.navCamera,
                          selected: _index == 1,
                          liveDot: widget.viewModel.cameraService.isLive ||
                              widget.viewModel.isPcCameraLive,
                          onTap: () => setState(() => _index = 1),
                        ),
                        _NavTab(
                          icon: CupertinoIcons.doc_on_clipboard,
                          label: strings.navClipboard,
                          selected: _index == 2,
                          badge: widget.viewModel.clipboard.length,
                          onTap: () => setState(() => _index = 2),
                        ),
                        _NavTab(
                          icon: CupertinoIcons.slider_horizontal_3,
                          label: strings.navSettings,
                          selected: _index == 3,
                          onTap: () => setState(() => _index = 3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
    this.liveDot = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;
  final bool liveDot;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.accent : c.inkSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, size: 20, color: color),
                if (liveDot)
                  Positioned(
                    right: -5,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF3B30),
                        shape: BoxShape.circle,
                      ),
                    ),
                  )
                else if (badge > 0)
                  Positioned(
                    right: -8,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: c.accent,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        badge > 9 ? '9+' : '$badge',
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
