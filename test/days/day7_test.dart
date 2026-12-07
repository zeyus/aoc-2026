import 'package:test/test.dart';
import 'package:aoc_2026/days/day7.dart';

void main() {
  final String day7TestData = '''
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
''';

  test('correct number of locations', () {
    final day7 = Day7();
    day7.parse(day7TestData.trim().split('\n'));
    expect(day7.resolvedLocations.length, equals(7));
  });

  test('shovel location is correct', () {
    final day7 = Day7();
    day7.parse(day7TestData.trim().split('\n'));
    final shovel = day7.resolvedLocations['SHOVEL']!;
    expect(shovel.$1, equals(10185));
    expect(shovel.$2, equals(13797));
  });
}
