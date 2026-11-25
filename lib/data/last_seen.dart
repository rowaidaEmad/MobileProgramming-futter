// Pure Dart: easy to use and test without Firebase or Flutter.
String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) return 'never seen';
  final difference = (now ?? DateTime.now()).difference(
    DateTime.fromMillisecondsSinceEpoch(millis),
  );
  if (difference.inMinutes < 1) return 'just now';
  if (difference.inHours < 1) return '${difference.inMinutes} min ago';
  if (difference.inDays < 1) return '${difference.inHours} h ago';
  return '${difference.inDays} d ago';
}
