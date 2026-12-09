import 'package:test/test.dart';
import 'package:aoc_2026/days/day9.dart';

void main() {
  final List<String> day9TestData = [
    '''
...#..
......
F...F.
L..7..
......
...#..
''',
    '''
..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........
''',
  ];
  final List<MainboardResult> day9TestOutput = [
    (
      design: '''
F-7#F7
L.....
F..JF.
L..7..
F.....
L-J#LJ
''',
      utime: 290521,
    ),
    (
      design: '''
F7F-.....7
|||F..|L..
..||FJL-..
...LJF-..J
L..7#L..-7
F..JF-.F7|
|F7#L..|||
|||F...JLJ
||||..---7
LJLJL----J
''',
      utime: 1853455,
    ),
  ];

  group('Day 9', () {
    test('Part 1', () {
      for (var i = 0; i < day9TestData.length; i++) {
        final day9 = Day9();
        day9.parse(day9TestData[i].trim().split('\n'), part: 1);
        final result = day9.solve(1);
        expect(result.design, day9TestOutput[i].design.trim());
        expect(result.utime, day9TestOutput[i].utime);
      }
    });
  });
}
