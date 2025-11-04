enum BlockchainTransactionStatus {
  pending(0, "Pending"),
  confirmed(1, "Confirmed"),
  failed(2, "Failed"),
  ;

  final int value;
  final String label;

  const BlockchainTransactionStatus(this.value, this.label);

  factory BlockchainTransactionStatus.fromValue(int value) {
    return values.firstWhere(
      (e) => e.value == value,
      orElse: () => BlockchainTransactionStatus.pending,
    );
  }
}
