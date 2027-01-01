import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';

/// Charismatic, visual-first 4-page Apple HIG onboarding showcase.
/// Each slide tells its story purely through rich hardware & Bento visuals
/// with subtle live motion — clear even before reading a single word.
class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    required this.strings,
    required this.onComplete,
  });

  final AppStrings strings;
  final VoidCallback onComplete;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController();
  late final AnimationController _motion;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 3) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = widget.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final slides = [
      _SlideData(
        eyebrow: s.ob1Eyebrow,
        title: s.ob1Title,
        body: s.ob1Body,
        illustration: _AnimatedBridgeShowcase(
          colors: c,
          isDark: isDark,
          motion: _motion,
        ),
      ),
      _SlideData(
        eyebrow: s.ob2Eyebrow,
        title: s.ob2Title,
        body: s.ob2Body,
        illustration: _BrowserQrShowcase(colors: c, isDark: isDark),
      ),
      _SlideData(
        eyebrow: s.ob3Eyebrow,
        title: s.ob3Title,
        body: s.ob3Body,
        illustration: _LiveCameraBentoShowcase(
          colors: c,
          isDark: isDark,
          strings: s,
          motion: _motion,
        ),
      ),
      _SlideData(
        eyebrow: s.ob4Eyebrow,
        title: s.ob4Title,
        body: s.ob4Body,
        illustration: _PrivacyVaultShowcase(
          colors: c,
          isDark: isDark,
          isTr: s.isTr,
        ),
      ),
    ];

    final isLast = _page == slides.length - 1;

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 14, 0),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(7),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 26,
                          height: 26,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Text(
                        'Portline',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: c.ink,
                        ),
                      ),
                      const Spacer(),
                      if (!isLast)
                        TextButton(
                          onPressed: widget.onComplete,
                          child: Text(
                            s.skip,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: c.inkSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Swipeable Pages
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: slides.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (context, index) {
                      final slide = slides[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Rich Visual Showcase Stage
                            Container(
                              width: double.infinity,
                              height: 268,
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: c.border, width: 1),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(
                                      isDark ? 0.35 : 0.05,
                                    ),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: slide.illustration,
                            ),
                            const SizedBox(height: 28),
                            Text(
                              slide.eyebrow,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                                color: c.accent,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              slide.title,
                              style: TextStyle(
                                fontSize: 25,
                                height: 1.18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              slide.body,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: c.inkSecondary,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Indicators & Primary Action
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 22),
                  child: Row(
                    children: [
                      Row(
                        children: List.generate(slides.length, (i) {
                          final active = i == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.only(right: 6),
                            width: active ? 24 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: active ? c.accent : c.border,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: c.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLast ? s.getStarted : s.next,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              isLast
                                  ? CupertinoIcons.checkmark
                                  : CupertinoIcons.arrow_right,
                              size: 16,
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
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.illustration,
  });

  final String eyebrow;
  final String title;
  final String body;
  final Widget illustration;
}

/// Slide 1: Animated Titanium iPhone ↔ Aluminum Laptop with gliding photo packet + 0 MB Hotspot pill
class _AnimatedBridgeShowcase extends StatelessWidget {
  const _AnimatedBridgeShowcase({
    required this.colors,
    required this.isDark,
    required this.motion,
  });

  final PortlineColors colors;
  final bool isDark;
  final AnimationController motion;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Subtle architectural dot grid
        Positioned.fill(
          child: CustomPaint(
            painter: _DotGridPainter(
              color: colors.border.withOpacity(isDark ? 0.5 : 0.7),
            ),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Mini Titanium iPhone
                  Container(
                    width: 64,
                    height: 118,
                    decoration: BoxDecoration(
                      color: const Color(0xFF141416),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF8C8980),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.18),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colors.canvas,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 5),
                          Container(
                            width: 18,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: const Color(0xFF141416),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            CupertinoIcons.photo_fill,
                            size: 22,
                            color: colors.accent,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 28,
                            height: 4,
                            decoration: BoxDecoration(
                              color: colors.border,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  ),

                  // Animated Transfer Track
                  Expanded(
                    child: SizedBox(
                      height: 60,
                      child: AnimatedBuilder(
                        animation: motion,
                        builder: (context, _) {
                          final t = Curves.easeInOutCubic.transform(
                            motion.value,
                          );
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              // Dotted signal line
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: List.generate(
                                  6,
                                  (_) => Container(
                                    width: 5,
                                    height: 2,
                                    decoration: BoxDecoration(
                                      color: colors.border,
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                              // Gliding file packet pill
                              Align(
                                alignment: Alignment(-0.85 + (t * 1.7), 0),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: colors.accent,
                                    borderRadius: BorderRadius.circular(9),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colors.accent.withOpacity(0.35),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.arrow_right,
                                    size: 15,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),

                  // Mini Brushed Aluminum Laptop
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 112,
                        height: 76,
                        decoration: BoxDecoration(
                          color: const Color(0xFF141416),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(10),
                          ),
                          border: Border.all(
                            color: const Color(0xFF9C9990),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.16),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(4.5),
                        child: Container(
                          decoration: BoxDecoration(
                            color: colors.canvas,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                CupertinoIcons.checkmark_circle_fill,
                                size: 22,
                                color: colors.statusOnline,
                              ),
                              const SizedBox(height: 5),
                              Container(
                                width: 46,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: colors.border,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 132,
                        height: 8,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Color(0xFFC4C2BA),
                              Color(0xFFE5E3DC),
                              Color(0xFFC4C2BA),
                            ],
                          ),
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Feature Pill: Wi-Fi + 0 MB Hotspot
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: colors.canvas,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(CupertinoIcons.wifi, size: 13, color: colors.accent),
                  const SizedBox(width: 6),
                  Text(
                    'Wi-Fi  •  Hotspot (0 MB)',
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Slide 2: Sleek PC Browser Window + Floating QR Card (Zero PC Install!)
class _BrowserQrShowcase extends StatelessWidget {
  const _BrowserQrShowcase({required this.colors, required this.isDark});

  final PortlineColors colors;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DotGridPainter(
              color: colors.border.withOpacity(isDark ? 0.5 : 0.7),
            ),
          ),
        ),
        // Browser Window Mockup
        Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.canvas,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.border, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.35 : 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                // Browser Chrome Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(13),
                    ),
                    border: Border(bottom: BorderSide(color: colors.border)),
                  ),
                  child: Row(
                    children: [
                      const _TrafficDot(color: Color(0xFFFF5F57)),
                      const SizedBox(width: 5),
                      const _TrafficDot(color: Color(0xFFFEBC2E)),
                      const SizedBox(width: 5),
                      const _TrafficDot(color: Color(0xFF28C840)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colors.canvas,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: colors.statusOnline,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '192.168.1.200:8420',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: colors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Browser Body: Drop Target + QR
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 5,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: colors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: colors.accentSoft,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    CupertinoIcons.paperclip,
                                    size: 18,
                                    color: colors.accent,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Drag & Drop',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: colors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: colors.border),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  CupertinoIcons.qrcode,
                                  size: 46,
                                  color: colors.ink,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Scan QR',
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: colors.inkSecondary,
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Slide 3: Bento Showcase — Live HD Camera + Audio Wave + HEIC→JPG + ZIP + Clipboard
class _LiveCameraBentoShowcase extends StatelessWidget {
  const _LiveCameraBentoShowcase({
    required this.colors,
    required this.isDark,
    required this.strings,
    required this.motion,
  });

  final PortlineColors colors;
  final bool isDark;
  final AppStrings strings;
  final AnimationController motion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          // Top Bento Card: Live HD Camera + Audio Waveform
          Expanded(
            flex: 6,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF141416),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF28282C),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 3.5,
                              backgroundColor: Color(0xFFFF3B30),
                            ),
                            SizedBox(width: 5),
                            Text(
                              'LIVE • HD',
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        CupertinoIcons.mic_fill,
                        size: 14,
                        color: Color(0xFF34C759),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Animated Audio Bars + Camera Icon
                  Row(
                    children: [
                      const Icon(
                        CupertinoIcons.videocam_fill,
                        size: 26,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 12),
                      AnimatedBuilder(
                        animation: motion,
                        builder: (context, _) {
                          return Row(
                            children: List.generate(7, (i) {
                              final h = 6 +
                                  14 *
                                      (0.5 +
                                          0.5 *
                                              math.sin(
                                                (motion.value * 2 * math.pi) +
                                                    i * 0.85,
                                              ));
                              return Container(
                                width: 3.5,
                                height: h,
                                margin: const EdgeInsets.only(right: 3.5),
                                decoration: BoxDecoration(
                                  color: colors.accent,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                      const Spacer(),
                      const Text(
                        'iPhone ↔ PC',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          // Bottom Bento Row: HEIC→JPG, ZIP, Clipboard
          Expanded(
            flex: 4,
            child: Row(
              children: [
                _BentoTile(
                  colors: colors,
                  icon: CupertinoIcons.photo,
                  title: 'HEIC → JPG',
                ),
                const SizedBox(width: 10),
                _BentoTile(
                  colors: colors,
                  icon: CupertinoIcons.archivebox_fill,
                  title: '1-Click ZIP',
                ),
                const SizedBox(width: 10),
                _BentoTile(
                  colors: colors,
                  icon: CupertinoIcons.doc_on_clipboard_fill,
                  title: strings.navClipboard,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.colors,
    required this.icon,
    required this.title,
  });

  final PortlineColors colors;
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: colors.canvas,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: colors.border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: colors.accent),
            const SizedBox(height: 6),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: colors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide 4: Local Security Vault with 6-Digit Monospace PIN & Zero Cloud Pill
class _PrivacyVaultShowcase extends StatelessWidget {
  const _PrivacyVaultShowcase({
    required this.colors,
    required this.isDark,
    required this.isTr,
  });

  final PortlineColors colors;
  final bool isDark;
  final bool isTr;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _DotGridPainter(
              color: colors.border.withOpacity(isDark ? 0.5 : 0.7),
            ),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: colors.accentSoft,
                shape: BoxShape.circle,
                border: Border.all(color: colors.border),
              ),
              child: Icon(
                CupertinoIcons.lock_shield_fill,
                size: 34,
                color: colors.accent,
              ),
            ),
            const SizedBox(height: 18),
            // 6-digit PIN tiles
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['4', '8', '2', ' ', '9', '1', '0'].map((ch) {
                if (ch == ' ') return const SizedBox(width: 10);
                return Container(
                  width: 34,
                  height: 42,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: colors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border, width: 1.2),
                  ),
                  child: Text(
                    ch,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: colors.ink,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
              decoration: BoxDecoration(
                color: colors.canvas,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: colors.statusOnline,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    isTr ? 'Bulut Yok • %100 Yerel Wi-Fi' : 'Zero Cloud • 100% Local',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: colors.ink,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TrafficDot extends StatelessWidget {
  const _TrafficDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _DotGridPainter extends CustomPainter {
  _DotGridPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const spacing = 18.0;
    for (double y = spacing; y < size.height; y += spacing) {
      for (double x = spacing; x < size.width; x += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DotGridPainter oldDelegate) =>
      oldDelegate.color != color;
}
