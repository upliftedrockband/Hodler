class ChangeTaxExemptionPeriodRequestContract {
  final int newTaxExemptionMinimumHoldingPeriod;

  const ChangeTaxExemptionPeriodRequestContract({
    required this.newTaxExemptionMinimumHoldingPeriod,
  });

  Map<String, dynamic> toJson() => {
        'newTaxExemptionMinimumHoldingPeriod':
            newTaxExemptionMinimumHoldingPeriod,
      };
}
