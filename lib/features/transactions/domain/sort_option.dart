enum SortOption {
  date('Date'),
  fiatAmount('Fiat Amount'),
  btcAmount('BTC Amount'),
  marketPrice('Market Price');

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
