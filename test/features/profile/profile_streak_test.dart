import 'package:examtree/features/profile/presentation/profile_screen_v6.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2027, 1, 1, 12);

  test('Multiple attempts on one date count once across a year boundary', () {
    expect(testDayStreak([
      DateTime(2026, 12, 31, 23),
      DateTime(2027, 1, 1, 7),
      DateTime(2026, 12, 31, 13),
      DateTime(2026, 12, 30),
    ], now), 3);
  });

  test('Yesterday still counts before the first test today', () {
    expect(testDayStreak([DateTime(2026, 12, 31)], now), 1);
  });

  test('A missed day breaks the streak', () {
    expect(testDayStreak([now, DateTime(2026, 12, 30)], now), 1);
    expect(testDayStreak([DateTime(2026, 12, 30)], now), 0);
    expect(testDayStreak([], now), 0);
  });
}
