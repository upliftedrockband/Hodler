enum SortOption {
  date('Date'),
  amount('Amount'),
  type('Type');

  final String label;

  const SortOption(this.label);
}

enum SortOrder {
  ascending,
  descending;

  SortOrder toggle() {
    return this == ascending ? descending : ascending;
  }
}
