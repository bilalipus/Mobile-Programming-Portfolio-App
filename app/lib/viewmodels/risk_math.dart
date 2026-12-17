import 'dart:math';

import '../models/portfolio_risk.dart';

/// Trading days in a year, used to turn daily volatility into yearly.
const tradingDaysPerYear = 252;

/// A difference of this many levels or more counts as a mismatch.
const riskMismatchThreshold = 2;

/// Daily returns of a price series: r(t) = p(t) / p(t-1) - 1.
/// [100, 110, 99] -> [0.10, -0.10]
List<double> dailyReturns(List<double> prices) => [
  for (var t = 1; t < prices.length; t++) prices[t] / prices[t - 1] - 1,
];

/// Sample covariance matrix Σ of several return series of the same length.
/// Σ[i][j] says how assets i and j move together; Σ[i][i] is i's variance.
List<List<double>> covarianceMatrix(List<List<double>> returns) {
  final means = [
    for (final series in returns)
      series.reduce((a, b) => a + b) / series.length,
  ];
  return [
    for (var i = 0; i < returns.length; i++)
      [
        for (var j = 0; j < returns.length; j++)
          _covariance(returns[i], returns[j], means[i], means[j]),
      ],
  ];
}

double _covariance(List<double> a, List<double> b, double meanA, double meanB) {
  var sum = 0.0;
  for (var t = 0; t < a.length; t++) {
    sum += (a[t] - meanA) * (b[t] - meanB);
  }
  return sum / (a.length - 1);
}

/// Portfolio volatility σ = √(wᵀ Σ w), made yearly with √252.
/// [weights] are each asset's share of the portfolio and add up to 1.
double annualVolatility(List<double> weights, List<List<double>> covariance) {
  var variance = 0.0;
  for (var i = 0; i < weights.length; i++) {
    for (var j = 0; j < weights.length; j++) {
      variance += weights[i] * covariance[i][j] * weights[j];
    }
  }
  return sqrt(variance) * sqrt(tradingDaysPerYear);
}

/// Maps yearly volatility to the 1–7 risk class of investment funds.
/// Upper limits: 0.5% · 2% · 5% · 10% · 15% · 25% · above.
int riskClassForVolatility(double volatility) {
  const upperLimits = [0.005, 0.02, 0.05, 0.10, 0.15, 0.25];
  for (var i = 0; i < upperLimits.length; i++) {
    if (volatility < upperLimits[i]) return i + 1;
  }
  return 7;
}

/// Compares the portfolio's level with the user's profile level.
RiskFit compareRisk({required int profile, required int portfolio}) {
  final difference = portfolio - profile;
  if (difference >= riskMismatchThreshold) return RiskFit.riskier;
  if (difference <= -riskMismatchThreshold) return RiskFit.safer;
  return RiskFit.fits;
}
