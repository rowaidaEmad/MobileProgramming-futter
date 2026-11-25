// Sheet 5 bonus: both travelers calculate the same conversation id.
String chatIdFor(String a, String b) {
  final ids = [a, b];
  ids.sort();
  return ids.join('_');
}
