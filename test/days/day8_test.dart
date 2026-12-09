import 'package:test/test.dart';
import 'package:aoc_2026/days/day8.dart';

void main() {
  final String day8TestData = '''
Seed: abcde
Password start: 60
Password length: 8
''';
  final String day8TestOutput =
      'abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc';
  final String testPassword = 'dceacbed';
  test('parsing input works', () {
    final day8 = Day8();
    day8.parse(day8TestData.trim().split('\n'));
    expect(day8.pg.seed, equals('abcde'));
    expect(day8.pg.start, equals(60));
    expect(day8.pg.length, equals(8));
  });

  test('password generation works', () {
    final day8 = Day8();
    day8.parse(day8TestData.trim().split('\n'));
    final password = day8.pg.expandSeed();
    expect(password, equals(testPassword));
    final bufStr = String.fromCharCodes(day8.pg.buf!);
    expect(day8TestOutput, startsWith(bufStr));
  });
}
