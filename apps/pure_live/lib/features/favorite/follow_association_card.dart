import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:live_core/live_core.dart';
import 'package:live_ui/live_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pure_live/features/favorite/favorite_rules.dart';
import 'package:pure_live/features/favorite/follow_associations.dart';
import 'package:pure_live/i18n/i18n.dart';
import 'package:pure_live/routes/app_navigator.dart';
import 'package:pure_live/shared/rooms/room_texts.dart';
import 'package:pure_live/shared/rooms/room_cards.dart';

/// One followed person with explicitly linked platform accounts.
class FollowAssociationCard extends ConsumerWidget {
  /// Creates the card and its platform-filtered account list.
  const new({required this.association, required this.platform, required this.group, this.onLongPress, super.key});

  /// The full association.
  final FollowAssociation association;

  /// The selected platform filter.
  final String platform;

  /// The selected status tab.
  final FollowGroup group;

  /// Opens the representative followed account's actions.
  final VoidCallback? onLongPress;

  static const _previewCount = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final members = association.visibleMembers(platform);
    final primary = association.members.firstWhere((room) => onPlatform(room, platform));
    final name = _name(primary);
    final status = _summary();
    final base = watchAudiencePolicy(ref).cardOf(primary);
    final card = LiveRoomCard(
      data: RoomCardData(
        platformId: base.platformId,
        title: status,
        anchorName: name,
        avatarUrl: base.avatarUrl,
        coverUrl: base.coverUrl,
        isLive: association.live.isNotEmpty,
        audience: base.audience,
        platformName: base.platformName,
        introLine: _memberSummary(members),
      ),
      appearance: watchCardAppearance(ref),
      dense: false,
      mixedPlatforms: true,
      onTap: () => unawaited(_open(context, name: name, members: members)),
      onLongPress: onLongPress,
    );
    return card;
  }

  String _memberSummary(List<LiveRoom> members) => members
      .take(_previewCount)
      .map((room) => '${platformName(room.platform)} · ${_name(room)}')
      .followedBy(members.length > _previewCount ? ['+${members.length - _previewCount}'] : const [])
      .join('  ');

  String _summary() {
    final live = association.live.length;
    if (live > 0) {
      return i18n('favorite_association_live', args: {'count': '$live', 'total': '${association.members.length}'});
    }
    if (association.pending > 0) return i18n('favorite_association_unconfirmed');
    if (association.members.any((room) => groupOf(room) == FollowGroup.replay)) {
      return i18n('favorite_association_replay');
    }
    return i18n('offline_room_title');
  }

  Future<void> _open(BuildContext context, {required String name, required List<LiveRoom> members}) async {
    final playable = group == FollowGroup.offline
        ? const <LiveRoom>[]
        : members.where((room) => groupOf(room) == group).toList(growable: false);
    final room = playable.length == 1 ? playable.single : await _choose(context, name, members, playable: playable);
    if (room != null && context.mounted) {
      await AppNavigator.toLiveRoomDetail(liveRoom: room, playlist: playable);
    }
  }

  Future<LiveRoom?> _choose(
    BuildContext context,
    String name,
    List<LiveRoom> members, {
    required List<LiveRoom> playable,
  }) => showAppDialog<LiveRoom>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: name,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final room in members)
            ListTile(
              leading: PlatformLogo(room.platform),
              title: Text('${platformName(room.platform)} · ${_name(room)}'),
              subtitle: Text([_status(room), if (room.title.isNotEmpty) room.title].join(' · ')),
              onTap: playable.contains(room) ? () => Navigator.of(dialogContext).pop(room) : null,
            ),
        ],
      ),
    ),
  );

  String _status(LiveRoom room) => room.isLiveStatusPending
      ? i18n('favorite_association_unconfirmed')
      : switch (groupOf(room)) {
          FollowGroup.live => i18n('favorite_association_on_air'),
          FollowGroup.replay => i18n('favorite_association_replay'),
          FollowGroup.offline => i18n('offline_room_title'),
        };

  String _name(LiveRoom room) => room.displayNick(platformName(room.platform));
}
