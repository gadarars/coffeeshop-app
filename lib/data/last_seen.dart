// Plain Dart: no Flutter, no Firebase, so it is easy to test.

String lastSeenText(int? millis, {DateTime? now}) {
  if (millis == null) return 'never seen';
  final current = now ?? DateTime.now();
  final diff = current.difference(DateTime.fromMillisecondsSinceEpoch(millis));
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inHours < 1) return '${diff.inMinutes} min ago';
  if (diff.inDays < 1) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}

/// Turns the value of a status/{uid} node into the text shown on screen.
String presenceText(Object? value, {DateTime? now}) {
  if (value is! Map) return 'never seen'; // no node yet
  if (value['state'] == 'online') return 'Online';
  final last = value['lastSeen'];
  return 'Last seen ${lastSeenText(last is int ? last : null, now: now)}';
}
