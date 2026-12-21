import 'dart:ui' show Locale;

import '../l10n/app_localizations.dart';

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

/// The questions shown in the test, in English. Used for scoring (the
/// points do not depend on the language) and in tests.
final List<RiskQuestion> riskQuestions = buildRiskQuestions(
  lookupAppLocalizations(const Locale('en')),
);

/// The questions with their texts in [l]'s language. Each option's points
/// are the risk level it supports; the scoring is in calculateRiskProfile.
List<RiskQuestion> buildRiskQuestions(AppLocalizations l) => [
  // ---- Ability to take risk ----
  RiskQuestion(
    text: l.q1,
    dimension: RiskDimension.capacity,
    hint: l.q1Hint,
    options: [
      RiskOption(l.q1o1, 7),
      RiskOption(l.q1o2, 6),
      RiskOption(l.q1o3, 5),
      RiskOption(l.q1o4, 4),
      RiskOption(l.q1o5, 3),
      RiskOption(l.q1o6, 2),
    ],
  ),
  RiskQuestion(
    text: l.q2,
    dimension: RiskDimension.capacity,
    hint: l.q2Hint,
    options: [
      RiskOption(l.q2o1, 1),
      RiskOption(l.q2o2, 2),
      RiskOption(l.q2o3, 3),
      RiskOption(l.q2o4, 4),
      RiskOption(l.q2o5, 6),
      RiskOption(l.q2o6, 7),
    ],
  ),
  RiskQuestion(
    text: l.q3,
    dimension: RiskDimension.capacity,
    hint: l.q3Hint,
    options: [
      RiskOption(l.q3o1, 1),
      RiskOption(l.q3o2, 3),
      RiskOption(l.q3o3, 5),
      RiskOption(l.q3o4, 7),
    ],
  ),
  RiskQuestion(
    text: l.q4,
    dimension: RiskDimension.capacity,
    options: [
      RiskOption(l.q4o1, 2),
      RiskOption(l.q4o2, 3),
      RiskOption(l.q4o3, 5),
      RiskOption(l.q4o4, 7),
    ],
  ),
  RiskQuestion(
    text: l.q5,
    dimension: RiskDimension.capacity,
    options: [
      RiskOption(l.q5o1, 2),
      RiskOption(l.q5o2, 3),
      RiskOption(l.q5o3, 5),
      RiskOption(l.q5o4, 7),
    ],
  ),

  // ---- Willingness to take risk ----
  RiskQuestion(
    text: l.q6,
    dimension: RiskDimension.tolerance,
    hint: l.q6Hint,
    // points = riskClassForVolatility(loss / 1.645)
    options: [
      RiskOption(l.q6o1, 1),
      RiskOption(l.q6o2, 2), // 3%: σ ≈ 1.8%
      RiskOption(l.q6o3, 3), // 7%: σ ≈ 4.3%
      RiskOption(l.q6o4, 4), // 15%: σ ≈ 9.1%
      RiskOption(l.q6o5, 5), // 22%: σ ≈ 13.4%
      RiskOption(l.q6o6, 6), // 35%: σ ≈ 21.3%
      RiskOption(l.q6o7, 7), // σ > 21.3%
    ],
  ),
  RiskQuestion(
    text: l.q7,
    dimension: RiskDimension.tolerance,
    hint: l.q7Hint,
    // Each range is average ± 1.645 σ of a portfolio in that risk level.
    options: [
      RiskOption(l.q7o1, 2), // σ 1.5%
      RiskOption(l.q7o2, 3), // σ 4%
      RiskOption(l.q7o3, 4), // σ 8%
      RiskOption(l.q7o4, 5), // σ 12%
      RiskOption(l.q7o5, 6), // σ 20%
      RiskOption(l.q7o6, 7), // σ 30%
    ],
  ),
  RiskQuestion(
    text: l.q8,
    dimension: RiskDimension.tolerance,
    options: [
      RiskOption(l.q8o1, 1),
      RiskOption(l.q8o2, 3),
      RiskOption(l.q8o3, 5),
      RiskOption(l.q8o4, 7),
    ],
  ),
  RiskQuestion(
    text: l.q9,
    dimension: RiskDimension.tolerance,
    options: [
      RiskOption(l.q9o1, 2),
      RiskOption(l.q9o2, 3),
      RiskOption(l.q9o3, 5),
      RiskOption(l.q9o4, 7),
    ],
  ),
  RiskQuestion(
    text: l.q10,
    dimension: RiskDimension.tolerance,
    options: [
      RiskOption(l.q10o1, 2),
      RiskOption(l.q10o2, 3),
      RiskOption(l.q10o3, 4),
      RiskOption(l.q10o4, 6),
      RiskOption(l.q10o5, 7),
    ],
  ),
];
