import 'package:test/test.dart';
import 'package:aoc_2026/days/day4.dart';

void main() {
  final String day4TestData = '''
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
''';
  final String day4TestDataEdges = '''
???
?????
??
bbbbbbb
rgbrgbrgbr
rgbv
rgb
rg
r
''';
  test('parsing to ints', () {
    final day4 = Day4();
    day4.parse(day4TestData.trim().split('\n'));
    expect(day4.codes.length, equals(6));
    expect(day4.codes[0], equals([1, 4, 5, 1, 4, 5, 1, 4, 5, 1]));
    expect(day4.codes[1], equals([0, 1, 6]));
    expect(day4.codes[2], equals([2, 0, 0, 6, 0, 0, 0, 3]));
    expect(day4.codes[3], equals([0, 0, 5, 4, 0, 6, 0, 0]));
    expect(day4.codes[4], equals([0, 0, 5, 0, 0, 0, 0, 0]));
    expect(day4.codes[5], equals([0, 0, 0]));
  });

  test('basic edge cases', () {
    final day4 = Day4();
    day4.parse(day4TestDataEdges.trim().split('\n'));
    expect(day4.findShortestSequence(0), equals(1));
    expect(day4.findShortestSequence(1), equals(1));
    expect(day4.findShortestSequence(2), equals(1));
    expect(day4.findShortestSequence(3), equals(1));
    expect(day4.findShortestSequence(4), equals(3));
    expect(day4.findShortestSequence(5), equals(4));
    expect(day4.findShortestSequence(6), equals(3));
    expect(day4.findShortestSequence(7), equals(2));
    expect(day4.findShortestSequence(8), equals(1));
  });

  // test('actual data', () {
  //   final day4 = Day4();
  //   day4.parse(day4TestData.trim().split('\n'));
  //   expect(day4.findShortestSequence(0), equals(3));
  //   expect(day4.findShortestSequence(1), equals(2));
  //   expect(day4.findShortestSequence(2), equals(5));
  //   expect(day4.findShortestSequence(3), equals(4));
  //   expect(day4.findShortestSequence(4), equals(1));
  //   expect(day4.findShortestSequence(5), equals(1));
  // });
}
