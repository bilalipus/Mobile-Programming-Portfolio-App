/// The two sides of an investor's risk profile.
enum RiskDimension {
  /// Ability to take risk: can the user's finances survive a loss?
  capacity('Your situation'),

  /// Willingness to take risk: how much swing is the user comfortable with?
  tolerance('Your comfort with risk');

  const RiskDimension(this.label);
  final String label;
}

/// One answer and the risk level (1–7) it is compatible with.
class RiskOption {
  const RiskOption(this.text, this.points);

  final String text;

  /// The highest risk level this answer supports, on the same 1–7 scale
  /// as the portfolio's measured risk.
  final int points;
}

/// One question of the risk assessment test.
class RiskQuestion {
  const RiskQuestion({
    required this.text,
    required this.dimension,
    required this.options,
    this.hint,
  });

  final String text;
  final RiskDimension dimension;
  final List<RiskOption> options;

  /// Extra explanation shown under the question.
  final String? hint;
}

/// How likely a "bad year" is in the questions: the worst 5% of years.
/// For normally distributed yearly returns that is 1.645 standard
/// deviations below the average, so a maximum loss L means a yearly
/// volatility of about σ = L / 1.645 (see riskClassForVolatility).
const badYearZ = 1.645;

/// Which option of the age question (the first one) fits [age].
int ageOptionIndex(int age) => switch (age) {
  < 30 => 0,
  < 40 => 1,
  < 50 => 2,
  < 60 => 3,
  < 70 => 4,
  _ => 5,
};

/// The questions shown in the test. Each option's points are the risk
/// level it supports; the scoring is in calculateRiskProfile.
const riskQuestions = [
  // ---- Ability to take risk ----
  RiskQuestion(
    text: 'How old are you?',
    dimension: RiskDimension.capacity,
    hint: 'Younger investors have more years to recover from a loss.',
    options: [
      RiskOption('Under 30', 7),
      RiskOption('30–39', 6),
      RiskOption('40–49', 5),
      RiskOption('50–59', 4),
      RiskOption('60–69', 3),
      RiskOption('70 or older', 2),
    ],
  ),
  RiskQuestion(
    text: 'When will you need most of this money?',
    dimension: RiskDimension.capacity,
    hint: 'Riskier assets need more time to make up for bad years.',
    options: [
      RiskOption('Within 1 year', 1),
      RiskOption('In 1–2 years', 2),
      RiskOption('In 2–3 years', 3),
      RiskOption('In 3–5 years', 4),
      RiskOption('In 5–10 years', 6),
      RiskOption('In more than 10 years', 7),
    ],
  ),
  RiskQuestion(
    text: 'How many months of expenses do you have saved for emergencies?',
    dimension: RiskDimension.capacity,
    hint: 'Without a cushion you may have to sell at a loss.',
    options: [
      RiskOption('None', 1),
      RiskOption('Less than 3 months', 3),
      RiskOption('3–6 months', 5),
      RiskOption('More than 6 months', 7),
    ],
  ),
  RiskQuestion(
    text: 'What share of your total savings is this portfolio?',
    dimension: RiskDimension.capacity,
    options: [
      RiskOption('More than 75%', 2),
      RiskOption('50–75%', 3),
      RiskOption('25–50%', 5),
      RiskOption('Less than 25%', 7),
    ],
  ),
  RiskQuestion(
    text: 'How would you describe your income?',
    dimension: RiskDimension.capacity,
    options: [
      RiskOption('No regular income', 2),
      RiskOption('Irregular', 3),
      RiskOption('Regular, but it could change', 5),
      RiskOption('Regular and secure', 7),
    ],
  ),

  // ---- Willingness to take risk ----
  RiskQuestion(
    text: 'In a bad year, what is the largest loss you could accept '
        'without selling?',
    dimension: RiskDimension.tolerance,
    hint: 'A "bad year" is one of the worst 1 in 20 years.',
    // points = riskClassForVolatility(loss / 1.645)
    options: [
      RiskOption('I do not want any loss', 1),
      RiskOption('Up to 3%', 2), // σ ≈ 1.8%
      RiskOption('Up to 7%', 3), // σ ≈ 4.3%
      RiskOption('Up to 15%', 4), // σ ≈ 9.1%
      RiskOption('Up to 22%', 5), // σ ≈ 13.4%
      RiskOption('Up to 35%', 6), // σ ≈ 21.3%
      RiskOption('More than 35%', 7), // σ > 21.3%
    ],
  ),
  RiskQuestion(
    text: 'You invest ₺100,000 for one year. Which range of outcomes '
        'would you choose?',
    dimension: RiskDimension.tolerance,
    hint: 'Worst and best case in 19 out of 20 years. Higher possible '
        'gains come with deeper possible losses.',
    // Each range is average ± 1.645 σ of a portfolio in that risk level.
    options: [
      RiskOption('₺100,500 to ₺105,500', 2), // σ 1.5%
      RiskOption('₺98,500 to ₺111,500', 3), // σ 4%
      RiskOption('₺94,000 to ₺120,000', 4), // σ 8%
      RiskOption('₺89,000 to ₺129,000', 5), // σ 12%
      RiskOption('₺78,000 to ₺144,000', 6), // σ 20%
      RiskOption('₺64,000 to ₺162,000', 7), // σ 30%
    ],
  ),
  RiskQuestion(
    text: 'Your ₺100,000 falls to ₺80,000 in two months. What do you do?',
    dimension: RiskDimension.tolerance,
    options: [
      RiskOption('Sell everything', 1),
      RiskOption('Sell some of it', 3),
      RiskOption('Wait and do nothing', 5),
      RiskOption('Buy more while it is cheap', 7),
    ],
  ),
  RiskQuestion(
    text: 'What have you invested in before?',
    dimension: RiskDimension.tolerance,
    options: [
      RiskOption('Nothing yet', 2),
      RiskOption('Deposits, gold or foreign currency', 3),
      RiskOption('Funds or a few stocks', 5),
      RiskOption('Stocks regularly, crypto or derivatives', 7),
    ],
  ),
  RiskQuestion(
    text: 'What is your main goal?',
    dimension: RiskDimension.tolerance,
    options: [
      RiskOption('Keep up with inflation without losing money', 2),
      RiskOption('A steady income', 3),
      RiskOption('Balanced growth', 4),
      RiskOption('Long-term growth', 6),
      RiskOption('Maximum growth, even with big swings', 7),
    ],
  ),
];
