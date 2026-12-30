import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/portline_theme.dart';

/// Tactile Swiss/Braun minimalist Laptop hardware illustration.
/// Tapping the center of the laptop screen opens the attachment picker.
class LaptopDropStage extends StatelessWidget {
  const LaptopDropStage({
    super.key,
    required this.isRunning,
    required this.connectedClients,
    required this.title,
    required this.subtitle,
    required this.onTapScreen,
  });

  final bool isRunning;
  final int connectedClients;
  final String title;
  final String subtitle;
  final VoidCallback onTapScreen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bezelColor = isDark ? const Color(0xFF2B2A27) : const Color(0xFF1F1E1C);
    final baseColor = isDark ? const Color(0xFF3A3834) : const Color(0xFFDAD7CE);
    final baseShadow = isDark ? const Color(0xFF242320) : const Color(0xFFC4C0B5);

    return Column(
      children: [
        // Laptop lid & bezel
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Container(
            decoration: BoxDecoration(
              color: bezelColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
                bottom: Radius.circular(4),
              ),
              border: Border.all(
                color: isDark ? c.border : const Color(0xFF32302D),
                width: 1,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
            child: Column(
              children: [
                // Tiny webcam dot on top bezel
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 7),
                  decoration: BoxDecoration(
                    color: isRunning && connectedClients > 0
                        ? c.statusOnline
                        : const Color(0xFF4A4843),
                    shape: BoxShape.circle,
                  ),
                ),
                // Interactive Laptop Screen
                Material(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(8),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTapScreen,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 22,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: c.border, width: 1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Center tactile Paperclip / Send button
                          Container(
                            width: 50,
                            height: 50,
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
                              size: 24,
                              color: c.accent,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.2,
                              color: c.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: c.inkSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        // Laptop aluminum deck / base
        Container(
          height: 12,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(2),
              bottom: Radius.circular(10),
            ),
            border: Border.all(color: baseShadow, width: 1),
          ),
          alignment: Alignment.topCenter,
          child: Container(
            width: 54,
            height: 4,
            decoration: BoxDecoration(
              color: baseShadow,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(4),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
