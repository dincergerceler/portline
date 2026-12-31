import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../domain/models/app_settings.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';
import '../../../core/widgets/surface_card.dart';
import '../../home/view_models/portline_view_model.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({
    super.key,
    required this.viewModel,
    required this.strings,
  });

  final PortlineViewModel viewModel;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final st = viewModel.settings;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        // 1. Device & Network
        SectionHeader(title: strings.sectionDevice),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ValueRow(
                label: strings.deviceName,
                value: st.deviceName,
                onTap: () => _editTextDialog(
                  context,
                  title: strings.deviceName,
                  initialValue: st.deviceName,
                  onSave: (val) => viewModel.updateSettings(
                    st.copyWith(deviceName: val),
                    restartServer: false,
                  ),
                ),
              ),
              _Hairline(color: c.border),
              _ValueRow(
                label: strings.portNumber,
                value: '${st.port}',
                monospaceValue: true,
                onTap: () => _editPortDialog(context, st),
              ),
              _Hairline(color: c.border),
              _ValueRow(
                label: strings.localIpLabel,
                value: viewModel.localIp,
                monospaceValue: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 2. Security
        SectionHeader(title: strings.sectionSecurity),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SwitchRow(
                label: strings.pinProtection,
                subtitle: strings.pinProtectionSub,
                value: st.pinEnabled,
                onChanged: (v) => viewModel.updateSettings(
                  st.copyWith(pinEnabled: v),
                ),
              ),
              if (st.pinEnabled) ...[
                _Hairline(color: c.border),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          strings.activePin,
                          style: TextStyle(fontSize: 14, color: c.ink),
                        ),
                      ),
                      Text(
                        '${st.pinCode.substring(0, 3)} ${st.pinCode.substring(3)}',
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(width: 12),
                      InkWell(
                        onTap: viewModel.regeneratePin,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: c.surfaceAlt,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            strings.regeneratePin,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: c.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              _Hairline(color: c.border),
              _ValueRow(
                label: strings.localOnlyLabel,
                value: strings.localOnlyValue,
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 3. Media & Format
        SectionHeader(title: strings.sectionMedia),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SwitchRow(
                label: strings.heicConvert,
                subtitle: strings.heicConvertSub,
                value: st.convertHeicToJpg,
                onChanged: (v) => viewModel.updateSettings(
                  st.copyWith(convertHeicToJpg: v),
                ),
              ),
              _Hairline(color: c.border),
              _SwitchRow(
                label: strings.preserveExif,
                subtitle: strings.preserveExifSub,
                value: st.preserveMetadata,
                onChanged: (v) => viewModel.updateSettings(
                  st.copyWith(preserveMetadata: v),
                ),
              ),
              _Hairline(color: c.border),
              _SwitchRow(
                label: strings.autoSave,
                subtitle: strings.autoSaveSub,
                value: st.autoSaveReceived,
                onChanged: (v) => viewModel.updateSettings(
                  st.copyWith(autoSaveReceived: v),
                ),
              ),
              _Hairline(color: c.border),
              _ValueRow(
                label: strings.openPortlineFolder,
                value: '',
                onTap: () => viewModel.openReceivedFolder(),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 4. Appearance & Behavior
        SectionHeader(title: strings.sectionApp),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Text(
                      strings.theme,
                      style: TextStyle(fontSize: 14, color: c.ink),
                    ),
                    const Spacer(),
                    CupertinoSlidingSegmentedControl<ThemePreference>(
                      groupValue: st.themePreference,
                      backgroundColor: c.surfaceAlt,
                      thumbColor: c.surface,
                      children: {
                        ThemePreference.light: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            strings.themeLight,
                            style: TextStyle(fontSize: 12, color: c.ink),
                          ),
                        ),
                        ThemePreference.dark: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            strings.themeDark,
                            style: TextStyle(fontSize: 12, color: c.ink),
                          ),
                        ),
                        ThemePreference.system: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            strings.themeSystem,
                            style: TextStyle(fontSize: 12, color: c.ink),
                          ),
                        ),
                      },
                      onValueChanged: (pref) {
                        if (pref != null) {
                          viewModel.updateSettings(
                            st.copyWith(themePreference: pref),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
              _Hairline(color: c.border),
              _ValueRow(
                label: strings.language,
                value: AppStrings.displayNameFor(st.languageCode),
                onTap: () => _showLanguagePicker(context, st),
              ),
              _Hairline(color: c.border),
              _SwitchRow(
                label: strings.keepAwake,
                value: st.keepScreenAwake,
                onChanged: (v) => viewModel.updateSettings(
                  st.copyWith(keepScreenAwake: v),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // 5. Maintenance & Info
        SectionHeader(title: strings.sectionMaintenance),
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _ValueRow(
                label: strings.replayIntro,
                value: '',
                onTap: viewModel.replayOnboarding,
              ),
              _Hairline(color: c.border),
              InkWell(
                onTap: () {
                  viewModel.clearHistory();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(strings.historyCleared),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Text(
                        strings.clearHistory,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: c.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _Hairline(color: c.border),
              _ValueRow(
                label: strings.version,
                value: '1.0.0 (Build 1)',
                monospaceValue: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showLanguagePicker(BuildContext context, AppSettings st) {
    final c = context.colors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        side: BorderSide(color: c.border),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.65,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 12),
                decoration: BoxDecoration(
                  color: c.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Row(
                  children: [
                    Text(
                      strings.language,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.border),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: AppStrings.languages.length,
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, indent: 20, color: c.border),
                  itemBuilder: (context, idx) {
                    final opt = AppStrings.languages[idx];
                    final selected = st.languageCode == opt.code;
                    return ListTile(
                      title: Text(
                        opt.nativeName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                          color: selected ? c.accent : c.ink,
                        ),
                      ),
                      trailing: selected
                          ? Icon(
                              CupertinoIcons.checkmark,
                              size: 18,
                              color: c.accent,
                            )
                          : null,
                      onTap: () {
                        viewModel.updateSettings(
                          st.copyWith(languageCode: opt.code),
                        );
                        Navigator.of(ctx).pop();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editTextDialog(
    BuildContext context, {
    required String title,
    required String initialValue,
    required ValueChanged<String> onSave,
  }) async {
    final c = context.colors;
    final ctrl = TextEditingController(text: initialValue);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.border),
        ),
        title: Text(title, style: TextStyle(fontSize: 16, color: c.ink)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: c.ink, fontSize: 14),
          decoration: InputDecoration(
            filled: true,
            fillColor: c.canvas,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: c.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.cancel, style: TextStyle(color: c.inkSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.accent),
            onPressed: () {
              final val = ctrl.text.trim();
              if (val.isNotEmpty) onSave(val);
              Navigator.of(ctx).pop();
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }

  Future<void> _editPortDialog(BuildContext context, AppSettings st) async {
    final c = context.colors;
    final ctrl = TextEditingController(text: '${st.port}');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.border),
        ),
        title: Text(
          strings.portNumber,
          style: TextStyle(fontSize: 16, color: c.ink),
        ),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: TextStyle(
            fontFamily: 'monospace',
            color: c.ink,
            fontSize: 15,
          ),
          decoration: InputDecoration(
            hintText: '1024 - 65535',
            filled: true,
            fillColor: c.canvas,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: c.border),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(strings.cancel, style: TextStyle(color: c.inkSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: c.accent),
            onPressed: () {
              final parsed = int.tryParse(ctrl.text.trim());
              if (parsed != null && parsed >= 1024 && parsed <= 65535) {
                viewModel.updateSettings(
                  st.copyWith(port: parsed),
                  restartServer: true,
                );
              }
              Navigator.of(ctx).pop();
            },
            child: Text(strings.save),
          ),
        ],
      ),
    );
  }
}

class _Hairline extends StatelessWidget {
  const _Hairline({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, indent: 16, color: color);
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.monospaceValue = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool monospaceValue;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 14, color: c.ink),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontFamily: monospaceValue ? 'monospace' : null,
                fontSize: monospaceValue ? 13 : 13.5,
                color: c.inkSecondary,
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(
                CupertinoIcons.chevron_right,
                size: 14,
                color: c.inkTertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 14, color: c.ink)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(fontSize: 12, color: c.inkSecondary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          CupertinoSwitch(
            value: value,
            activeTrackColor: c.statusOnline,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
