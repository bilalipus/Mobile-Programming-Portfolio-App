/// How risky the user's portfolio is, measured from past prices.
class PortfolioRisk {
  const PortfolioRisk({
    required this.annualVolatility,
    required this.riskClass,
    required this.days,
  });

  /// Typical yearly swing of the portfolio's value: 0.12 means 12%.
  final double annualVolatility;

  /// The same number on the 1–7 scale used for investment funds.
  final int riskClass;

  /// How many trading days of prices the calculation used.
  final int days;
}

/// How the portfolio's risk compares with the user's risk profile.
enum RiskFit { fits, riskier, safer }
