enum MarketPeriod {
  day('1d'),
  week('1w'),
  month('1m'),
  year('1y');

  final String value;

  const MarketPeriod(this.value);
  static MarketPeriod fromValue(String value) {
    return MarketPeriod.values.firstWhere(
      (period) => period.value == value,
      orElse: () => throw ArgumentError('Invalid market period: $value'),
    );
  }
}
