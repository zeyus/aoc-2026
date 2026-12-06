import 'package:test/test.dart';
import 'package:aoc_2026/days/day6.dart';

void main() {
  final String day6TestData = '''
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
''';

  test('Expect correct number of nodes and corners', () {
    final day6 = Day6();
    day6.parse(day6TestData.trim().split('\n'));
    expect(day6.net.nodes.length, equals(9));
    expect(day6.net.nodes.where((n) => n.isCorner).length, equals(4));
    expect(
      day6.net.corners.map((n) => n.nodeId).toList()..sort(),
      equals([2, 3, 4, 7]),
    );
  });

  test('Expect correct side lengths', () {
    final day6 = Day6();
    day6.parse(day6TestData.trim().split('\n'));
    final Node corner = day6.net.corners.first;
    day6.net.calcSideLength(corner);
    final Map<Node, int> sideLengths = day6.net.lengths;
    expect(sideLengths.length, equals(2));
    expect(sideLengths.values.any((e) => e != 3), isFalse);
  });

  test('expect center node ID is correctly found', () {
    final day6 = Day6();
    day6.parse(day6TestData.trim().split('\n'));
    day6.net.calcSideLength(day6.net.corners.first);
    final centerNode = day6.net.crawl(
      day6.net.sides.first,
      day6.net.sides.last,
    );
    expect(centerNode, isNotNull);
    expect(centerNode!.nodeId, equals(6));
  });
}
