/// What we know about the user's investor profile.
class UserProfile {
  const UserProfile({required this.riskScore, this.capacity, this.tolerance});

  /// Result of the risk test, from 1 (most cautious) to 7 (most daring):
  /// the lower of [capacity] and [tolerance].
  final int riskScore;

  /// Ability to take risk (1–7). Null for scores saved by older versions.
  final int? capacity;

  /// Willingness to take risk (1–7). Null for older scores.
  final int? tolerance;
}

/// Typical yearly swing (volatility) of each risk level, as text.
/// Same bands as riskClassForVolatility.
const riskLevelSwings = [
  'under 0.5%', // 1
  '0.5–2%', // 2
  '2–5%', // 3
  '5–10%', // 4
  '10–15%', // 5
  '15–25%', // 6
  'over 25%', // 7
];
