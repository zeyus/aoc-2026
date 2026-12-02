import 'package:test/test.dart';
import 'package:aoc_2026/days/day2.dart';

void main() {
  final String day1TestData = '''
obbvb
''';
  final Map<String, int> examplePrograms = {
    'obbvb': 16,
    'roygbv': 11,
    'vbgyor': 30,
    'vvvvvv': 35,
  };

  final Map<String, int> exampleMaxPrograms = {
    'rybryb': 32,
    'vrvbvg': 33,
    'groovyyoyo': 55,
    'roygbvroygbvroygbv': 103,
  };

  final Map<String, String> exampleMaxSeq = {
    'rybryb': 'rrbbyy',
    'vrvbvg': 'rvvvbg',
  };
  test('ensure basic distances', () {
    final day2 = Day2();
    expect(day2.distanceToString('r', 'r'), equals(6));
    expect(day2.distanceToString('r', 'o'), equals(1));
    expect(day2.distanceToString('g', 'y'), equals(5));
  });

  test('ensure program parses', () {
    final day2 = Day2();
    day2.parse(day1TestData.trim().split('\n'));
    expect(day2.program, equals([1, 4, 4, 5, 4]));
  });

  test('ensure program distances are calculated correctly', () {
    final day2 = Day2();
    day2.parse(day1TestData.trim().split('\n'));
    expect(day2.distanceTo(1, 4), equals(3));
    expect(day2.distanceTo(4, 5), equals(1));
    expect(day2.distanceTo(5, 4), equals(5));
  });

  test('check solutions against examples', () {
    for (final program in examplePrograms.entries) {
      final day2 = Day2();
      day2.parse([program.key]);
      expect(day2.solve(1), equals(program.value));
    }
  });

  test('sequences match example max', () {
    for (final program in exampleMaxSeq.entries) {
      final day2 = Day2();
      day2.parse([program.key]);
      expect(
        day2.maxProgram.map((e) => day2.waypoint(e)).join(''),
        equals(program.value),
      );
    }
  });

  test('check solutions against max examples', () {
    for (final program in exampleMaxPrograms.entries) {
      final day2 = Day2();
      day2.parse([program.key]);
      expect(day2.solve(2), equals(program.value));
    }
  });
}
