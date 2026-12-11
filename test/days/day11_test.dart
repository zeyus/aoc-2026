import 'package:test/test.dart';
import 'package:aoc_2026/days/day11.dart';

void main() {
  final String day11TestData = '''
acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359
''';
  final int day11TestOutput = 3545;

  group('Day 11', () {
    test('Part 1', () {
      final day11 = Day11();
      day11.parse(day11TestData.trim().split('\n'), part: 1);
      final result = day11.solve(1);
      expect(result, equals(day11TestOutput));
    });
  });
}
