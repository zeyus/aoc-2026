import 'package:test/test.dart';
import 'package:aoc_2026/days/day10.dart';

void main() {
  final List<String> day10TestData = [
    '''
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
''',
  ];

  group('Day 10', () {
    group('Part 1', () {
      test('correct number of super mazes, sub mazes, robots and targets', () {
        for (var i = 0; i < day10TestData.length; i++) {
          final day10 = Day10();
          day10.parse(day10TestData[i].trim().split('\n'), part: 1);
          expect(day10.superMazes.length, equals(3));
          expect(day10.superMazes[0].robots.length, equals(3));
          expect(day10.superMazes[0].targets.length, equals(3));
          expect(day10.superMazes[1].robots.length, equals(4));
          expect(day10.superMazes[1].targets.length, equals(4));
          expect(day10.superMazes[2].robots.length, equals(3));
          expect(day10.superMazes[2].targets.length, equals(3));
        }
      });
      test('correct paths found for robots', () {
        for (var i = 0; i < day10TestData.length; i++) {
          final day10 = Day10();
          day10.parse(day10TestData[i].trim().split('\n'), part: 1);
          final results = day10.solve(1);
          for (final result in results) {
            print(
              'Super maze ${result.id}, robot from ${result.start} to ${result.end}: ${result.instruction}, steps: ${result.steps}, path: ${result.path}',
            );
            expect(result.steps, greaterThan(0));
            expect(result.path.isNotEmpty, isTrue);
          }
        }
      });
    });
  });
}
