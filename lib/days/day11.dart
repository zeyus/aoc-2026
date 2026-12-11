import 'package:aoc_2026/util/aoc.dart';

class BadAcc {
  static int acc = 0;
  static final RegExp accRe = RegExp(
    r'acc = (?<v1>acc|-?[0-9]+) (?<op>[+-]) (?<v2>acc|-?[0-9]+)( if acc (?<op2>[<>]) (?<cond>-?[0-9]+))?',
  );

  static int apply(String line) {
    final match = accRe.firstMatch(line);
    if (match == null) {
      throw Exception('Invalid acc line: $line');
    }
    final String? op2 = match.namedGroup('op2');
    if (op2 != null) {
      final String? cond = match.namedGroup('cond');
      if (cond == null) {
        throw Exception('Invalid acc line: $line');
      }
      final int condValue = int.parse(cond);
      if (op2 == '<' && acc >= condValue) {
        return acc;
      } else if (op2 == '>' && acc <= condValue) {
        return acc;
      }
    }
    final String? v1 = match.namedGroup('v1');
    final String? v2 = match.namedGroup('v2');
    final String? op = match.namedGroup('op');
    if (v1 == null || v2 == null || op == null) {
      throw Exception('Invalid acc line: $line');
    }
    final int v1Value = v1 == 'acc' ? acc : int.parse(v1);
    final int v2Value = v2 == 'acc' ? acc : int.parse(v2);
    if (op == '+') {
      acc = v1Value + v2Value;
    } else if (op == '-') {
      acc = v1Value - v2Value;
    } else {
      throw Exception('Invalid acc line: $line');
    }
    return acc;
  }

  static int add(int a, int b) => a + b;
  static int sub(int a, int b) => b - a;
  static int addIfGt(int a, int b, int test) => a > test ? a + b : a;
  static int addIfLt(int a, int b, int test) => a < test ? a + b : a;
  static int subIfGt(int a, int b, int test) => a > test ? b - a : a;
  static int subIfLt(int a, int b, int test) => a < test ? b - a : a;

  static int Function(int) prepare(String line) {
    final match = accRe.firstMatch(line);
    if (match == null) {
      throw Exception('Invalid acc line: $line');
    }
    final String? op2 = match.namedGroup('op2');
    final String? cond = match.namedGroup('cond');
    final String? v1 = match.namedGroup('v1');
    final String? v2 = match.namedGroup('v2');
    final String? op = match.namedGroup('op');
    if (v1 == null || v2 == null || op == null) {
      throw Exception('Invalid acc line: $line');
    }
    final int v1Value = v1 == 'acc' ? 0 : int.parse(v1);
    final int v2Value = v2 == 'acc' ? 0 : int.parse(v2);
    if (op2 != null && cond != null) {
      final int condValue = int.parse(cond);
      if (op2 == '<') {
        if (op == '+') {
          return (int acc) => addIfLt(acc, v2Value, condValue);
        } else if (op == '-') {
          return (int acc) => subIfLt(acc, v1Value, condValue);
        }
      } else if (op2 == '>') {
        if (op == '+') {
          return (int acc) => addIfGt(acc, v2Value, condValue);
        } else if (op == '-') {
          return (int acc) => subIfGt(acc, v1Value, condValue);
        }
      }
    } else {
      if (op == '+') {
        return (int acc) => add(acc, v2Value);
      } else if (op == '-') {
        return (int acc) => sub(acc, v1Value);
      }
    }
    throw Exception('Invalid acc line: $line');
  }
}

extension Runner on List<int Function(int)> {
  int run(int acc) {
    for (final func in this) {
      acc = func(acc);
    }
    return acc;
  }
}

class Day11 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/11

  Day11() : super(11, 2026);

  late final List<int Function(int)> chain;

  @override
  void parse(List<String> data, {int part = 1}) {
    if (part == 1) {
      BadAcc.acc = 2026;

      for (final line in data) {
        BadAcc.apply(line);
      }
      return;
    }
    chain = List<int Function(int)>.generate(
      data.length,
      (i) => BadAcc.prepare(data[i]),
      growable: false,
    );
  }

  @override
  int solve(int part) {
    if (part == 1) {
      return BadAcc.acc;
    }
    // The idea for part 2 -
    // we could start with the output (2026)
    // and reverse the ops.
    // for each conditional, we could create diverging ranges of values
    // in theory that wouldn't even require too much calculation
    // and at each split we would end up with a range, each conditional
    // can be split in 2, but, we would need to merge it at the end of
    // each run, because otherwise (with the puzzle input of 94 conditional)
    // we could end up with 2^94 ranges...no bueno
    return 0;
  }
}
