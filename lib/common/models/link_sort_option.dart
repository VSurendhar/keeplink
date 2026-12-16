/// How a links screen orders its links.
enum LinkSortOption {
  lastUpdatedNewest('Last Updated (Newest)'),
  lastUpdatedOldest('Last Updated (Oldest)'),
  createdNewest('Created (Newest)'),
  titleAscending('Title (A–Z)'),
  titleDescending('Title (Z–A)');

  const LinkSortOption(this.label);

  final String label;
}
