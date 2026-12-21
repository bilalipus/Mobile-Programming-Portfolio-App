/// Details the user enters in Settings.
class UserSettings {
  const UserSettings({this.name, this.age});

  /// How the app greets the user. Null: use the account's name.
  final String? name;

  /// Pre-fills the age question of the risk test.
  final int? age;

  static const minAge = 13;
  static const maxAge = 120;
}
