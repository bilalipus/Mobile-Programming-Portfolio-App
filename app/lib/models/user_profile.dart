/// What we know about the user's investor profile.
class UserProfile {
  const UserProfile({required this.riskScore});

  /// Result of the risk test, from 1 (most cautious) to 7 (most daring).
  final int riskScore;
}
