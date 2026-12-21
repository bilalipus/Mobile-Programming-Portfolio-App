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
