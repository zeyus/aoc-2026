import 'package:test/test.dart';
import 'package:aoc_2026/days/day3.dart';

void main() {
  final Map<int, List<List<String>>> treeGrids = {
    1: [
      ['#...#', '.....', '.....', '.....', '#...#'],
      ['.#..#', '.....', '.....', '.#..#', '.....'],
      ['.....', '.....', '.##..', '.##..', '.....'],
      ['#.###', '.##.#', '##.##', '.#.#.', '.##.#'],
    ],
    2: [
      ['#..#', '.##.', '.##.', '#..#'],
      ['#...#', '.....', '..#.#', '.....', '#.#.#'],
      [
        '#...#..',
        '.......',
        '..#...#',
        '.......',
        '#...#..',
        '.......',
        '..#...#',
      ],
      ['.##..', '.##.#', '.....', '#.##.', '..##.'],
    ],
    5: [
      ['#.#.#', '.....', '#.#.#', '.....', '#.#.#'],
    ],
    30: [
      ['#####', '#####', '#####', '#####', '#####'],
    ],
  };
  final Map<int, List<List<String>>> treeGrids2 = {
    1: [
      ['#...#', '.....', '.....', '.....', '#...#'],
      ['.#...', '....#', '.....', '#....', '...#.'],
      ['..#..', '.....', '#...#', '.....', '..#..'],
      [
        '....#..',
        '.......',
        '#......',
        '.......',
        '......#',
        '.......',
        '..#....',
      ],
    ],
    6: [
      [
        '#..#..#',
        '.......',
        '.......',
        '#..#..#',
        '.......',
        '.......',
        '#..#..#',
      ],
      [
        '..#....',
        '....#..',
        '.#....#',
        '...#...',
        '#....#.',
        '..#....',
        '....#..',
      ],
    ],
    5: [
      ['#.###', '.##.#', '##.##', '.#.#.', '.##.#'],
    ],
    196: [
      [
        '#######',
        '#######',
        '#######',
        '#######',
        '#######',
        '#######',
        '#######',
      ],
    ],
  };
  test('Matrix transpose', () {
    List<List<bool>> testMatrix = [
      [true, true, true],
      [false, false, false],
      [true, false, true],
    ];
    List<List<bool>> expectedTransposed = [
      [true, false, true],
      [true, false, false],
      [true, false, true],
    ];

    expect(testMatrix.T(), equals(expectedTransposed));
  });

  test('Diagonal search works as expected', () {
    List<List<bool>> testMatrix = [
      [true, true, true],
      [true, false, true],
      [true, true, true],
    ];
    List<Location> startPositions = [
      Location(0, 0),
      Location(0, 1),
      Location(1, 0),
      Location(1, 1),
    ];

    List<Set<Location>> expectedDiagonals = [
      {Location(2, 2)},
      {Location(1, 2)},
      {Location(2, 1)},
      {Location(2, 2)},
    ];

    for (int i = 0; i < startPositions.length; i++) {
      final result = testMatrix.diagonalSearch(startPositions[i]);
      expect(result, equals(expectedDiagonals[i]));
    }
  });

  treeGrids.forEach((treeCount, grids) {
    test(
      'Expect test input result matches example ($treeCount trees part1)',
      () {
        for (final grid in grids) {
          final day3 = Day3();
          day3.parse(grid);
          final result = day3.solve(1);
          expect(result, equals(treeCount));
        }
      },
    );
  });

  treeGrids2.forEach((treeCount, grids) {
    test(
      'Expect test input result matches example ($treeCount trees part2)',
      () {
        for (final grid in grids) {
          final day3 = Day3();
          day3.parse(grid);
          final result = day3.solve(2);
          expect(result, equals(treeCount));
        }
      },
    );
  });
}
