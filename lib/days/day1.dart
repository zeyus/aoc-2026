import 'package:aoc_2026/util/aoc.dart';

class Day1 extends Puzzle<int> {
  final Map<int, int> _idCounts = {};

  Day1() : super(1, 2026);

  @override
  void parse(List<String> data) {
    for (final line in data) {
      final id = int.tryParse(line);
      if (id != null) {
        _idCounts[id] = (_idCounts[id] ?? 0) + 1;
      }
    }
  }

  List<int> topN(int n) {
    final sortedIds = _idCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sortedIds.take(n).map((entry) => entry.key).toList();
  }

  List<int> bottomN(int n) {
    final sortedIds = _idCounts.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    return sortedIds.take(n).map((entry) => entry.key).toList();
  }

  @override
  int solve(int part) {
    return part == 1
        ? topN(3).reduce((a, b) => a * b)
        : bottomN(3).reduce((a, b) => a * b);
  }
}
