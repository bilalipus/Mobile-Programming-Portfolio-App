/// The greeting at the top of Home, from the device's clock:
///   05:00–11:59 Good morning
///   12:00–17:59 Good afternoon
///   18:00–04:59 Good evening
/// followed by the first name when we know it.
String greetingFor(DateTime time, String? name) {
  final hour = time.hour;
  final greeting = hour >= 5 && hour < 12
      ? 'Good morning'
      : hour >= 12 && hour < 18
      ? 'Good afternoon'
      : 'Good evening';
  final firstName = name?.trim().split(RegExp(r'\s+')).first ?? '';
  return firstName.isEmpty ? greeting : '$greeting, $firstName';
}
