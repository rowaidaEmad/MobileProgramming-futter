import 'package:flutter_test/flutter_test.dart';
import 'package:wanderlyapp/data/chat_id.dart';
import 'package:wanderlyapp/data/last_seen.dart';
import 'package:wanderlyapp/models/destination.dart';
import 'package:wanderlyapp/utils/validators.dart';

void main() {
  test('chat id is stable in both directions', () {
    expect(chatIdFor('bob', 'alice'), 'alice_bob');
    expect(chatIdFor('alice', 'bob'), chatIdFor('bob', 'alice'));
  });
  test('last seen handles missing, boundaries, and clock skew', () {
    final now = DateTime(2026, 11, 25, 12);
    String ago(Duration d) =>
        lastSeenText(now.subtract(d).millisecondsSinceEpoch, now: now);
    expect(lastSeenText(null, now: now), 'never seen');
    expect(ago(const Duration(seconds: 59)), 'just now');
    expect(ago(const Duration(minutes: 1)), '1 min ago');
    expect(ago(const Duration(hours: 1)), '1 h ago');
    expect(ago(const Duration(days: 1)), '1 d ago');
    expect(ago(const Duration(seconds: -5)), 'just now');
  });
  test(
    'validators reject blank input, short passwords and oversized messages',
    () {
      expect(Validators.validateName('  '), isNotNull);
      expect(Validators.validateEmail('bad'), isNotNull);
      expect(Validators.validatePhone(''), isNotNull);
      expect(Validators.validateTravelStyle(null), isNotNull);
      expect(Validators.validatePassword('12345'), isNotNull);
      expect(Validators.validatePassword('123456'), isNull);
      expect(Validators.validateMessage('  '), isNotNull);
      expect(Validators.validateMessage('a' * 501), isNotNull);
      expect(Validators.validateMessage('a' * 500), isNull);
    },
  );
  test('country fallback and SQLite map round trip preserve data', () {
    final d = Destination.fromJson({
      'name': 'Egypt',
      'capital': '',
      'region': 'Africa',
      'population': 100,
      'alpha2Code': 'EG',
    });
    expect(d.capital, 'N/A');
    expect(d.flagUrl, 'https://flagcdn.com/w80/eg.png');
    expect(Destination.fromMap(d.toMap()).toMap(), d.toMap());
  });
}
