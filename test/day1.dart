import 'package:test/test.dart';
import 'package:aoc_2026/days/day1.dart';

void main() {
  final String day1TestData = '''
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
''';
  test('Get the top n most frequent IDs', () {
    final day1 = Day1();
    day1.parse(day1TestData.trim().split('\n'));
    final top3 = day1.topN(3);
    expect(top3, containsAll([57, 43, 76]));
  });

  test('Expect test input result matches example (part one)', () {
    final day1 = Day1();
    day1.parse(day1TestData.trim().split('\n'));
    final result = day1.solve(1);
    expect(result, equals(186276));
  });

  test('Get the bottom n most frequent IDs', () {
    final day1 = Day1();
    day1.parse(day1TestData.trim().split('\n'));
    final top3 = day1.bottomN(3);
    expect(top3, containsAll([45, 78, 55]));
  });

  test('Expect test input result matches example (part two)', () {
    final day1 = Day1();
    day1.parse(day1TestData.trim().split('\n'));
    final result = day1.solve(2);
    expect(result, equals(193050));
  });
}
