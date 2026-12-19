import 'package:live_ui/live_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pure_live/features/live_play/danmaku/chat_text.dart';

/// A small mark in the chat list for a medal, role, or other label.
class ChatChip extends StatelessWidget {
  /// Creates the mark.
  const new({
    required this.text,
    required this.background,
    required this.style,
    this.leading,
    this.gradient,
    this.border,
    super.key,
  });

  /// The words.
  final String text;

  /// A picture before the words (such as a platform logo).
  final Widget? leading;

  /// The block's colour.
  final Color background;

  /// Optional native fan medal colours.
  final Gradient? gradient;

  /// Optional native fan medal outline.
  final BoxBorder? border;

  /// The words' style.
  final TextStyle? style;

  /// The chip text style of [theme]: 12, semibold, 18 high; grown or shrunk
  /// with the list's text size ([sizing], A08.15 c3), never under 12.
  static TextStyle? styleOf(ThemeData theme, [ChatSizing sizing = ChatSizing.standard]) =>
      sizing.piece(theme.textTheme.labelSmall?.emphasis.copyWith(fontSize: 12, height: 18 / 12), theme);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 5),
    child: DecoratedBox(
      // Round ends at any size (9 for the 18 high chip).
      decoration: BoxDecoration(
        color: background,
        gradient: gradient,
        border: border,
        borderRadius: BorderRadius.circular((style?.fontSize ?? 12) * (style?.height ?? 18 / 12) / 2),
      ),
      child: Padding(
        padding: EdgeInsets.only(left: leading == null ? 6 : 3, right: 6),
        child: switch (leading) {
          null => Text(text, style: style),
          final leading => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              // Flexible: a narrow list wraps the words as it wraps a chip
              // without a picture.
              if (text.isNotEmpty) ...[const SizedBox(width: 3), Flexible(child: Text(text, style: style))],
            ],
          ),
        },
      ),
    ),
  );
}
