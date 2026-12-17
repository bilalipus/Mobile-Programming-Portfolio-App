import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:riskfolio/models/portfolio_risk.dart';
import 'package:riskfolio/viewmodels/risk_math.dart';

void main() {
  test('daily returns compare each day with the day before', () {
    final returns = dailyReturns([100, 110, 99]);
    expect(returns[0], closeTo(0.10, 1e-12));
    expect(returns[1], closeTo(-0.10, 1e-12));
  });

  test('covariance matrix holds variances on its diagonal', () {
    // b always moves twice as much as a, in the same direction.
    final a = [0.01, -0.01, 0.01, -0.01];
    final b = [0.02, -0.02, 0.02, -0.02];
    final cov = covarianceMatrix([a, b]);

    final varianceA = 4 * 0.0001 / 3; // sample variance, divided by n - 1
    expect(cov[0][0], closeTo(varianceA, 1e-12));
    expect(cov[1][1], closeTo(4 * varianceA, 1e-12));
    expect(cov[0][1], closeTo(2 * varianceA, 1e-12));
    expect(cov[0][1], cov[1][0]); // the matrix is symmetric
  });

  test('one asset with 1% daily swings is about 15.9% a year', () {
    // σ = 0.01 per day -> 0.01 × √252 per year
    final volatility = annualVolatility(
      [1],
      [
        [0.0001],
      ],
    );
    expect(volatility, closeTo(0.01 * sqrt(252), 1e-12));
    expect(riskClassForVolatility(volatility), 6);
  });

  test('two unrelated assets split 50/50 lower the risk', () {
    final single = annualVolatility(
      [1],
      [
        [0.0001],
      ],
    );
    final mixed = annualVolatility(
      [0.5, 0.5],
      [
        [0.0001, 0],
        [0, 0.0001],
      ],
    );
    // Diversification: √(0.25 + 0.25) ≈ 0.71 of the single-asset risk.
    expect(mixed, closeTo(single * sqrt(0.5), 1e-12));
  });

  test('volatility bands map to the 1–7 scale', () {
    expect(riskClassForVolatility(0.004), 1);
    expect(riskClassForVolatility(0.01), 2);
    expect(riskClassForVolatility(0.03), 3);
    expect(riskClassForVolatility(0.08), 4);
    expect(riskClassForVolatility(0.12), 5);
    expect(riskClassForVolatility(0.20), 6);
    expect(riskClassForVolatility(0.40), 7);
  });

  test('a mismatch needs a gap of two levels or more', () {
    expect(compareRisk(profile: 3, portfolio: 4), RiskFit.fits);
    expect(compareRisk(profile: 3, portfolio: 5), RiskFit.riskier);
    expect(compareRisk(profile: 6, portfolio: 4), RiskFit.safer);
  });
}
