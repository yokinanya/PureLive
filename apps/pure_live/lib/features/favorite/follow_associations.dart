import 'package:live_core/live_core.dart';
import 'package:live_store/live_store.dart';
import 'package:pure_live/features/favorite/favorite_rules.dart';

/// View of an explicitly associated group, anchored to a real follow.
final class FollowAssociation {
  /// Creates a group presentation relative to one followed room.
  const new({required this.id, required this.anchor, required this.members});

  /// Stable association group identity.
  final String id;

  /// The materialized follow that gives the card its context.
  final LiveRoom anchor;

  /// Current member snapshots in stored association order.
  final List<LiveRoom> members;

  /// Confirmed live members in stored association order.
  List<LiveRoom> get live =>
      members.where((room) => room.isLiveNow && !SiteIds.isRetired(room.platform)).toList(growable: false);

  /// Members whose current status could not be confirmed.
  int get pending => members.where((room) => room.isLiveStatusPending).length;

  /// Members shown for the selected platform, with live accounts first.
  List<LiveRoom> visibleMembers(String platform) {
    final visible = members.where((room) => platform == SiteIds.all || room.platform == platform).toList();
    return [
      ...visible.where((room) => groupOf(room) == FollowGroup.live),
      ...visible.where((room) => groupOf(room) != FollowGroup.live),
    ];
  }
}

/// Keep the first visible followed account for each association.
List<LiveRoom> associationCardAnchors(List<LiveRoom> rooms, Map<String, FollowAssociation> associations) {
  final shown = <String>{};
  return rooms
      .where((room) {
        final association = associations[room.identityKey];
        return association == null || shown.add(association.id);
      })
      .toList(growable: false);
}

/// Include every member of any group intersecting the requested follows.
List<LiveRoom> expandFollowAssociations(List<LiveRoom> targets, List<RoomAssociationGroup> groups) {
  final keys = targets.map((room) => room.identityKey).toSet();
  return [
    ...targets,
    for (final group in groups)
      if (group.rooms.any((room) => keys.contains(room.identityKey)))
        for (final room in group.rooms)
          if (!keys.contains(room.identityKey)) room,
  ];
}

/// Map each followed member to its group's current presentation.
Map<String, FollowAssociation> projectFollowAssociations({
  required List<LiveRoom> follows,
  required List<RoomAssociationGroup> groups,
  required Map<String, LiveRoom> observations,
}) {
  final followed = {for (final room in follows) room.identityKey: room};
  return {
    for (final group in groups)
      for (final member in group.rooms)
        if (followed[member.identityKey] case final anchor?)
          member.identityKey: FollowAssociation(
            id: group.id,
            anchor: anchor,
            members: [
              for (final room in group.rooms) followed[room.identityKey] ?? observations[room.identityKey] ?? room,
            ],
          ),
  };
}
