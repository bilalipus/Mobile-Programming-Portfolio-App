/// One question of the risk assessment test.
class RiskQuestion {
  const RiskQuestion({required this.text, required this.options});

  final String text;

  /// Exactly three options, from most cautious to most daring.
  /// Option 0 is worth 1 point, option 1 is 2 points, option 2 is 3 points.
  final List<String> options;
}

/// The questions shown in the test. To add a question, add it here:
/// the scoring adapts to the number of questions automatically.
const riskQuestions = [
  RiskQuestion(
    text: 'How long do you plan to keep your investments?',
    options: ['Less than 1 year', '1–5 years', 'More than 5 years'],
  ),
  RiskQuestion(
    text: 'If your portfolio dropped 20% in a month, what would you do?',
    options: ['Sell everything', 'Wait and see', 'Buy more'],
  ),
  RiskQuestion(
    text: 'What is your main investment goal?',
    options: ['Protect my money', 'Steady growth', 'Maximum growth'],
  ),
  RiskQuestion(
    text: 'How much investing experience do you have?',
    options: ['None', 'Some', 'A lot'],
  ),
  RiskQuestion(
    text: 'What share of your savings would you invest?',
    options: ['Less than 25%', 'About half', 'Most of it'],
  ),
];
