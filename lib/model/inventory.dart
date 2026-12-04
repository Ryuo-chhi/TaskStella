class Inventory {
  final Set<String> ownedItemIds;
  final String equippedThemeId;
  final String equippedAvatarId;
  final String equippedSoundId;

  Inventory({
    Set<String> ownedItemIds = const {},
    this.equippedThemeId = '',
    this.equippedAvatarId = '',
    this.equippedSoundId = '',
  }) : ownedItemIds = Set.unmodifiable(ownedItemIds);

  bool isOwned(String itemId) => ownedItemIds.contains(itemId);

  Inventory copyWith({
    Set<String>? ownedItemIds,
    String? equippedThemeId,
    String? equippedAvatarId,
    String? equippedSoundId,
  }) {
    return Inventory(
      ownedItemIds: ownedItemIds ?? this.ownedItemIds,
      equippedThemeId: equippedThemeId ?? this.equippedThemeId,
      equippedAvatarId: equippedAvatarId ?? this.equippedAvatarId,
      equippedSoundId: equippedSoundId ?? this.equippedSoundId
    );
  }
}
