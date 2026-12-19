import 'package:live_core/live_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pure_live/i18n/i18n.dart';
import 'package:pure_live/routes/app_navigator.dart';
import 'package:pure_live/shared/rooms/room_texts.dart';

/// Sends through the user's Bilibili account. Incoming chat owns the message list.
class BilibiliDanmakuComposer extends StatefulWidget {
  /// Creates a composer bound to the current live room.
  const new({required this.site, required this.room, super.key});

  /// Adapter owning the current account and viewing identity.
  final BilibiliSite site;

  /// The room as resolved by the playback controller.
  final LiveRoom room;

  @override
  State<BilibiliDanmakuComposer> createState() => _BilibiliDanmakuComposerState();
}

class _BilibiliDanmakuComposerState extends State<BilibiliDanmakuComposer> {
  final _text = TextEditingController();
  bool _sending = false;

  Future<void> _send() async {
    final text = _text.text;
    if (_sending || text.trim().isEmpty) return;
    setState(() => _sending = true);
    try {
      await widget.site.sendDanmaku(room: widget.room, message: text);
      if (!mounted) return;
      if (_text.text == text) _text.clear();
      AppNavigator.toast(i18n('danmaku_real_sent'));
    } on SiteError catch (error) {
      if (mounted) AppNavigator.toast(i18n('danmaku_real_failed', args: {'reason': failureText(error)}));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.site.incognitoViewing) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Text(i18n('danmaku_real_incognito'), style: Theme.of(context).textTheme.bodySmall),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _text,
              decoration: InputDecoration(hintText: i18n('danmaku_real_input'), isDense: true),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) async => await _send(),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(onPressed: _sending ? null : _send, child: Text(i18n('danmaku_real_send'))),
        ],
      ),
    );
  }
}
