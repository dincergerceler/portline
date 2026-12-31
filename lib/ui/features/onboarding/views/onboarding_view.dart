import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';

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

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 3) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 280),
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

    final slides = [
      _SlideData(
        eyebrow: s.isTr ? '01 / DOĞRUDAN KÖPRÜ' : '01 / DIRECT BRIDGE',
        title: s.isTr
            ? 'iPhone ve PC arasında\nkablosuz hat.'
            : 'Wireless bridge between\niPhone and PC.',
        body: s.isTr
            ? 'Fotoğraf, 4K video ve belgeleri aynı Wi-Fi ağı üzerinden kalite kaybı olmadan saniyeler içinde aktarın.'
            : 'Transfer photos, 4K videos and documents over local Wi-Fi in seconds with zero compression.',
        illustration: _BridgeVisual(colors: c),
      ),
      _SlideData(
        eyebrow: s.isTr ? '02 / SIFIR KURULUM' : '02 / ZERO INSTALL',
        title: s.isTr
            ? 'Bilgisayara program\nkurmanıza gerek yok.'
            : 'Nothing to install\non your computer.',
        body: s.isTr
            ? 'Windows tarayıcısında ekrandaki kısa adresi açın veya QR kodu okutun. Sürükle-bırak ile anında gönderin.'
            : 'Open the local address in any Windows browser or scan the QR code. Drag and drop files right onto your phone.',
        illustration: _BrowserQrVisual(colors: c),
      ),
      _SlideData(
        eyebrow: s.isTr ? '03 / ANLIK PANO & GALERİ' : '03 / LIVE CLIPBOARD',
        title: s.isTr
            ? 'Tek dokunuşla galeri\nve canlı pano.'
            : 'One-tap Photos &\nlive clipboard.',
        body: s.isTr
            ? 'Fotoğraflarınızdan veya kameranızdan anında PC’ye gönderin; kopyaladığınız linkler iki cihaz arasında anında senkronize olsun.'
            : 'Send straight from Photos or Camera, and copy links or text between phone and PC instantaneously.',
        illustration: _ClipboardVisual(colors: c),
      ),
      _SlideData(
        eyebrow: s.isTr ? '04 / GİZLİLİK ÖNCE GELİR' : '04 / PRIVACY FIRST',
        title: s.isTr
            ? 'Bulut yok, hesap yok.\n%100 yerel ağ.'
            : 'No cloud, no account.\n100% local network.',
        body: s.isTr
            ? 'Dosyalarınız hiçbir dış sunucuya yüklenmez. Dilerseniz Ayarlar’dan 6 haneli oturum PIN kilidini aktif edebilirsiniz.'
            : 'Your files never leave your Wi-Fi network. Enable 6-digit session PIN lock anytime in Settings.',
        illustration: _SecurityVisual(colors: c),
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
                // Top Bar: Brand + Skip
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 14, 0),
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
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.3,
                          color: c.ink,
                        ),
                      ),
                      const Spacer(),
                      if (!isLast)
                        TextButton(
                          onPressed: widget.onComplete,
                          child: Text(
                            s.isTr ? 'Geç' : 'Skip',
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
                        padding: const EdgeInsets.symmetric(horizontal: 26),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Visual Stage
                            Container(
                              width: double.infinity,
                              height: 220,
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: c.border, width: 1),
                              ),
                              alignment: Alignment.center,
                              child: slide.illustration,
                            ),
                            const SizedBox(height: 30),
                            Text(
                              slide.eyebrow,
                              style: TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1.1,
                                color: c.accent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              slide.title,
                              style: TextStyle(
                                fontSize: 26,
                                height: 1.18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.6,
                                color: c.ink,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              slide.body,
                              style: TextStyle(
                                fontSize: 14.5,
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

                // Bottom Indicators + Action Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(26, 8, 26, 24),
                  child: Row(
                    children: [
                      Row(
                        children: List.generate(slides.length, (i) {
                          final active = i == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            margin: const EdgeInsets.only(right: 6),
                            width: active ? 22 : 7,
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
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLast
                                  ? (s.isTr ? 'Başla' : 'Get Started')
                                  : (s.isTr ? 'Devam Et' : 'Continue'),
                              style: const TextStyle(
                                fontSize: 14,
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

class _BridgeVisual extends StatelessWidget {
  const _BridgeVisual({required this.colors});
  final PortlineColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Mini iPhone
        Container(
          width: 48,
          height: 88,
          decoration: BoxDecoration(
            color: colors.canvas,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.ink, width: 2.2),
          ),
          padding: const EdgeInsets.all(5),
          child: Column(
            children: [
              Container(
                width: 14,
                height: 3.5,
                decoration: BoxDecoration(
                  color: colors.ink,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const Spacer(),
              Icon(CupertinoIcons.photo, size: 18, color: colors.inkSecondary),
              const Spacer(),
            ],
          ),
        ),
        const SizedBox(width: 16),
        // Bidirectional Vermilion Link
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.arrow_right, size: 22, color: colors.accent),
            const SizedBox(height: 2),
            Icon(CupertinoIcons.arrow_left, size: 22, color: colors.ink),
          ],
        ),
        const SizedBox(width: 16),
        // Mini Laptop
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 64,
              decoration: BoxDecoration(
                color: colors.canvas,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
                border: Border.all(color: colors.ink, width: 2.2),
              ),
              child: Icon(
                CupertinoIcons.desktopcomputer,
                size: 24,
                color: colors.inkSecondary,
              ),
            ),
            Container(
              width: 112,
              height: 7,
              decoration: BoxDecoration(
                color: colors.ink,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _BrowserQrVisual extends StatelessWidget {
  const _BrowserQrVisual({required this.colors});
  final PortlineColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: colors.canvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors.statusOnline,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'http://192.168.1.42:8420',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: colors.accentSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: colors.border),
          ),
          child: Icon(CupertinoIcons.qrcode, size: 34, color: colors.accent),
        ),
      ],
    );
  }
}

class _ClipboardVisual extends StatelessWidget {
  const _ClipboardVisual({required this.colors});
  final PortlineColors colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ChipIconBox(
          colors: colors,
          icon: CupertinoIcons.photo_on_rectangle,
          label: 'Galeri',
          accent: true,
        ),
        const SizedBox(width: 12),
        _ChipIconBox(
          colors: colors,
          icon: CupertinoIcons.doc_text,
          label: 'Belge',
        ),
        const SizedBox(width: 12),
        _ChipIconBox(
          colors: colors,
          icon: CupertinoIcons.doc_on_clipboard,
          label: 'Pano',
        ),
      ],
    );
  }
}

class _ChipIconBox extends StatelessWidget {
  const _ChipIconBox({
    required this.colors,
    required this.icon,
    required this.label,
    this.accent = false,
  });

  final PortlineColors colors;
  final IconData icon;
  final String label;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: accent ? colors.accentSoft : colors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 26, color: accent ? colors.accent : colors.ink),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: colors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecurityVisual extends StatelessWidget {
  const _SecurityVisual({required this.colors});
  final PortlineColors colors;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 66,
          height: 66,
          decoration: BoxDecoration(
            color: colors.accentSoft,
            shape: BoxShape.circle,
            border: Border.all(color: colors.border),
          ),
          child: Icon(
            CupertinoIcons.lock_shield_fill,
            size: 32,
            color: colors.accent,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: colors.canvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            '482  910',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              letterSpacing: 3,
              color: colors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
