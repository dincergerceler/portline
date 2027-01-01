import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/portline_theme.dart';

/// Photorealistic, hardware-accurate Laptop stage for the iPhone app.
/// Features anodized aluminum rim, obsidian glass bezel, webcam + active LED,
/// live desktop screen with Windows-style taskbar, recessed clutch hinge,
/// and 3D-perspective brushed aluminum deck with thumb notch and desk shadow.
class LaptopDropStage extends StatelessWidget {
  const LaptopDropStage({
    super.key,
    required this.isRunning,
    required this.connectedClients,
    this.connectedPcName,
    required this.title,
    required this.subtitle,
    required this.onTapScreen,
  });

  final bool isRunning;
  final int connectedClients;
  final String? connectedPcName;
  final String title;
  final String subtitle;
  final VoidCallback onTapScreen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final now = TimeOfDay.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Display Lid Assembly (Aluminum outer edge + Obsidian glass bezel)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
                bottom: Radius.circular(5),
              ),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFC8C5BC),
                  Color(0xFF8C8980),
                  Color(0xFFA8A59C),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.45 : 0.14),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(2),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF0D0D0E),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(16),
                  bottom: Radius.circular(4),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 10),
              child: Column(
                children: [
                  // Webcam lens + hardware privacy LED
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1B1E),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF2E3036),
                            width: 1,
                          ),
                        ),
                        child: Center(
                          child: Container(
                            width: 2.5,
                            height: 2.5,
                            decoration: const BoxDecoration(
                              color: Color(0xFF3E4C63),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isRunning && connectedClients > 0
                              ? c.statusOnline
                              : const Color(0xFF2A2B2E),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Interactive Real Desktop Screen
                  ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: onTapScreen,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: isDark
                                  ? const [
                                      Color(0xFF1D2228),
                                      Color(0xFF15181C),
                                    ]
                                  : const [
                                      Color(0xFFE9E7E0),
                                      Color(0xFFDCD9D0),
                                    ],
                            ),
                          ),
                          child: Column(
                            children: [
                              // Subtle desktop area with interactive window card
                              Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  18,
                                  16,
                                  16,
                                ),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: c.surface,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: c.border,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(
                                          isDark ? 0.35 : 0.08,
                                        ),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 46,
                                        height: 46,
                                        decoration: BoxDecoration(
                                          color: c.accentSoft,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: c.border,
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          CupertinoIcons.paperclip,
                                          size: 22,
                                          color: c.accent,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        title,
                                        style: TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.2,
                                          color: c.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        subtitle,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: c.inkSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Realistic Windows-style Bottom Taskbar
                              Container(
                                height: 24,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xE6111214)
                                      : const Color(0xEBF3F2EE),
                                  border: Border(
                                    top: BorderSide(
                                      color: isDark
                                          ? const Color(0xFF2B2D32)
                                          : const Color(0xFFD6D3C9),
                                      width: 0.7,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    // Minimal Windows 4-pane Start icon
                                    _WindowsStartMark(
                                      color: isDark
                                          ? const Color(0xFF8AB4F8)
                                          : const Color(0xFF2563EB),
                                    ),
                                    const SizedBox(width: 10),
                                    // Active Portline taskbar indicator
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF26282C)
                                            : const Color(0xFFE3E0D7),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 5,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              color: connectedPcName != null
                                                  ? c.statusOnline
                                                  : c.accent,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          ConstrainedBox(
                                            constraints: const BoxConstraints(
                                              maxWidth: 150,
                                            ),
                                            child: Text(
                                              connectedPcName ??
                                                  'Windows / Mac',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w600,
                                                color: c.ink,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Icon(
                                      CupertinoIcons.wifi,
                                      size: 11,
                                      color: c.inkSecondary,
                                    ),
                                    const SizedBox(width: 7),
                                    Text(
                                      timeStr,
                                      style: TextStyle(
                                        fontFamily: 'monospace',
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w500,
                                        color: c.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // 2. Recessed Dark Clutch Hinge
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF1A1A1B),
                  Color(0xFF323235),
                  Color(0xFF1A1A1B),
                ],
              ),
            ),
          ),
        ),

        // 3. Brushed Aluminum 3D Deck + Thumb Notch + Soft Desk Shadow
        CustomPaint(
          painter: _LaptopBasePainter(isDark: isDark),
          child: const SizedBox(
            width: double.infinity,
            height: 18,
          ),
        ),
      ],
    );
  }
}

class _WindowsStartMark extends StatelessWidget {
  const _WindowsStartMark({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 10,
      height: 10,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 4.3, height: 4.3, color: color),
              Container(width: 4.3, height: 4.3, color: color),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 4.3, height: 4.3, color: color),
              Container(width: 4.3, height: 4.3, color: color),
            ],
          ),
        ],
      ),
    );
  }
}

class _LaptopBasePainter extends CustomPainter {
  _LaptopBasePainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Soft desk shadow under base
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(isDark ? 0.42 : 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(10, 11, size.width - 20, 6),
        const Radius.circular(6),
      ),
      shadowPaint,
    );

    // Top metallic lip (trapezoid perspective)
    final topDeck = Path()
      ..moveTo(14, 0)
      ..lineTo(size.width - 14, 0)
      ..lineTo(size.width - 2, 7)
      ..lineTo(2, 7)
      ..close();

    final topPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: isDark
            ? const [
                Color(0xFF43423E),
                Color(0xFF5A5954),
                Color(0xFF494844),
                Color(0xFF5A5954),
                Color(0xFF43423E),
              ]
            : const [
                Color(0xFFD5D2C9),
                Color(0xFFECEAE2),
                Color(0xFFDDDAD1),
                Color(0xFFECEAE2),
                Color(0xFFD5D2C9),
              ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 7));
    canvas.drawPath(topDeck, topPaint);

    // Front brushed aluminum edge with rounded underside
    final frontEdge = RRect.fromRectAndCorners(
      Rect.fromLTWH(2, 7, size.width - 4, 6),
      bottomLeft: const Radius.circular(8),
      bottomRight: const Radius.circular(8),
    );
    final edgePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? const [Color(0xFF393834), Color(0xFF232220)]
            : const [Color(0xFFC8C5BC), Color(0xFFA7A399)],
      ).createShader(Rect.fromLTWH(0, 7, size.width, 6));
    canvas.drawRRect(frontEdge, edgePaint);

    // Center curved thumb notch
    final notchWidth = 54.0;
    final notchLeft = (size.width - notchWidth) / 2;
    final notchRect = RRect.fromRectAndCorners(
      Rect.fromLTWH(notchLeft, 7, notchWidth, 3.5),
      bottomLeft: const Radius.circular(4),
      bottomRight: const Radius.circular(4),
    );
    canvas.drawRRect(
      notchRect,
      Paint()
        ..color = isDark ? const Color(0xFF242320) : const Color(0xFF9F9B91),
    );
  }

  @override
  bool shouldRepaint(covariant _LaptopBasePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
