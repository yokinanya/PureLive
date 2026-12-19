import 'dart:async';

import 'package:live_core/live_core.dart';
import 'package:live_ui/live_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pure_live/features/favorite/follow_associations.dart';
import 'package:pure_live/i18n/i18n.dart';
import 'package:pure_live/routes/app_navigator.dart';
import 'package:pure_live/shared/rooms/room_grid.dart';
import 'package:pure_live/shared/rooms/room_texts.dart';

/// A live grid card that opens the group's only live room or offers a choice.
class FollowAssociationCard extends StatelessWidget {
  /// Creates the card for an association with at least one live member.
  const new({required this.association, required this.dense, super.key});

  /// The selected group's current status.
  final FollowAssociation association;

  /// Whether the grid is using its compact card layout.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final live = association.live;
    final pending = association.pending;
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      fit: StackFit.expand,
      children: [
        RoomGridCard(
          room: live.first,
          dense: dense,
          mixedPlatforms: true,
          sourceRooms: live,
          onOpen: () => unawaited(_open(context, live)),
        ),
        Positioned(
          top: 6,
          right: 6,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(color: scheme.surface, borderRadius: BorderRadius.circular(8)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                child: Text(
                  pending == 0
                      ? i18n('favorite_association_live', args: {'count': '${live.length}'})
                      : i18n(
                          'favorite_association_live_pending',
                          args: {'count': '${live.length}', 'pending': '$pending'},
                        ),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _open(BuildContext context, List<LiveRoom> live) async {
    final room = live.length == 1
        ? live.single
        : await showAppOptionDialog(
            context: context,
            title: association.anchor.displayNick(platformName(association.anchor.platform)),
            message: association.pending == 0
                ? null
                : i18n('favorite_association_pending', args: {'count': '${association.pending}'}),
            options: [
              for (final member in live)
                AppDialogOption(
                  value: member,
                  label: '${member.displayNick(platformName(member.platform))} · ${platformName(member.platform)}',
                  description: member.title.isEmpty ? member.displayNick(platformName(member.platform)) : member.title,
                ),
            ],
          );
    if (room == null || !context.mounted) return;
    await AppNavigator.toLiveRoomDetail(liveRoom: room, playlist: live);
  }
}
