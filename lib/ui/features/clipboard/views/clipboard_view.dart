import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/clipboard_entry.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/portline_theme.dart';
import '../../../core/widgets/surface_card.dart';
import '../../home/view_models/portline_view_model.dart';

class ClipboardView extends StatefulWidget {
  const ClipboardView({
    super.key,
    required this.viewModel,
    required this.strings,
  });

  final PortlineViewModel viewModel;
  final AppStrings strings;

  @override
  State<ClipboardView> createState() => _ClipboardViewState();
}

class _ClipboardViewState extends State<ClipboardView> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _dismissKeyboard() {
    _focusNode.unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      _dismissKeyboard();
      return;
    }
    widget.viewModel.sendTextToClipboard(text);
    _controller.clear();
    _dismissKeyboard();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      _controller.text = data.text!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = widget.strings;
    final entries = widget.viewModel.clipboard;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: _dismissKeyboard,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          SurfaceCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: 3,
                  minLines: 2,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _dismissKeyboard(),
                  onTapOutside: (_) => _dismissKeyboard(),
                  style: TextStyle(fontSize: 14.5, color: c.ink),
                  decoration: InputDecoration(
                    hintText: s.clipboardHint,
                    hintStyle: TextStyle(color: c.inkTertiary, fontSize: 13.5),
                    filled: true,
                    fillColor: c.canvas,
                    contentPadding: const EdgeInsets.all(12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: c.border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: c.border),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(11),
                      borderSide: BorderSide(color: c.accent, width: 1.4),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (_focusNode.hasFocus)
                      TextButton(
                        onPressed: _dismissKeyboard,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          visualDensity: VisualDensity.compact,
                        ),
                        child: Text(
                          s.isTr ? 'Klavyeyi Kapat' : 'Done',
                          style: TextStyle(
                            color: c.inkSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _paste,
                      icon: Icon(
                        CupertinoIcons.doc_on_clipboard,
                        size: 15,
                        color: c.inkSecondary,
                      ),
                      label: Text(
                        s.pasteFromClipboard,
                        style: TextStyle(color: c.inkSecondary, fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: _send,
                      style: FilledButton.styleFrom(
                        backgroundColor: c.accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        s.send,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: s.clipboardHeader.toUpperCase(),
            trailing: entries.isNotEmpty
                ? GestureDetector(
                    onTap: widget.viewModel.clearClipboard,
                    child: Text(
                      s.clear,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: c.accent,
                      ),
                    ),
                  )
                : null,
          ),
          if (entries.isEmpty)
            SurfaceCard(
              padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
              child: Text(
                s.clipboardEmpty,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: c.inkSecondary),
              ),
            )
          else
            ...entries.map(
              (entry) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(
                        entry.text,
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.45,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${entry.source == ClipboardSource.browser ? s.sourceBrowser : s.sourceDevice}  •  ${_formatTime(entry.createdAt)}',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              color: c.inkTertiary,
                            ),
                          ),
                          InkWell(
                            onTap: () {
                              Clipboard.setData(
                                ClipboardData(text: entry.text),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(s.copied),
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              child: Text(
                                s.isTr ? 'Kopyala' : 'Copy',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: c.accent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
