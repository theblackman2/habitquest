final class BadgeShareCardData {
  BadgeShareCardData({
    required String badgeTitle,
    required String badgeDescription,
    required String rarityLabel,
    required String levelLabel,
  }) : badgeTitle = badgeTitle.trim(),
       badgeDescription = badgeDescription.trim(),
       rarityLabel = rarityLabel.trim(),
       levelLabel = levelLabel.trim() {
    if (this.badgeTitle.isEmpty ||
        this.badgeDescription.isEmpty ||
        this.rarityLabel.isEmpty ||
        this.levelLabel.isEmpty) {
      throw ArgumentError('Badge share fields cannot be empty');
    }
  }

  final String badgeTitle;
  final String badgeDescription;
  final String rarityLabel;
  final String levelLabel;
}
