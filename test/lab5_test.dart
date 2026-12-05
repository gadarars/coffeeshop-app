import 'package:app2/data/chat_id.dart';
import 'package:app2/data/flat.dart';
import 'package:app2/data/last_seen.dart';
import 'package:app2/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 17, 14);
  int ago(Duration d) => now.subtract(d).millisecondsSinceEpoch;

  test('lastSeenText', () {
    expect(lastSeenText(null), 'never seen');
    expect(
      lastSeenText(ago(const Duration(seconds: 30)), now: now),
      'just now',
    );
    expect(
      lastSeenText(ago(const Duration(minutes: 5)), now: now),
      '5 min ago',
    );
    expect(lastSeenText(ago(const Duration(hours: 3)), now: now), '3 h ago');
    expect(lastSeenText(ago(const Duration(days: 2)), now: now), '2 d ago');
  });

  test('presenceText', () {
    expect(presenceText(null), 'never seen');
    expect(presenceText({'state': 'online'}), 'Online');
    expect(
      presenceText(
        {'state': 'offline', 'lastSeen': ago(const Duration(minutes: 12))},
        now: now,
      ),
      'Last seen 12 min ago',
    );
  });

  test('calibration only accepts a flat phone', () {
    expect(isLyingFlat(0.1, -0.2, 9.7), isTrue);
    expect(isLyingFlat(0, 9.81, 0), isFalse); // upright
    expect(isLyingFlat(0, 0, -9.81), isFalse); // face down
  });

  test('chatIdFor ignores the order of the two ids', () {
    expect(chatIdFor('b', 'a'), 'a_b');
    expect(chatIdFor('a', 'b'), 'a_b');
  });

  test('validatePassword needs at least 6 characters', () {
    expect(Validators.validatePassword(''), isNotNull);
    expect(Validators.validatePassword('12345'), isNotNull);
    expect(Validators.validatePassword('123456'), isNull);
  });
}
