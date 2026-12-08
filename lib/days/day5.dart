import 'package:aoc_2026/util/aoc.dart';
import 'package:collection/collection.dart';

import 'dart:math';

extension DecimalExtension on List<int> {
  int get toInt {
    int value = 0;
    for (final (i, v) in indexed) {
      final int i2 = length - 1 - i;
      value += pow(10, i2).round() * v;
    }
    return value;
  }
}

class MicroCalculator {
  int get length => displayedValue.length;
  int get toInt => displayedValue.toInt;
  String get display => displayedValue.join(",");
  static const int displayLength = 4;
  late final List<int> displayedValue;
  static const List<Operation? Function(String instruction)> operationTypes = [
    OctalOperation.fromInstruction,
    BackSpaceOperation.fromInstruction,
    Replace.fromInstruction,
    Div.fromInstruction,
    Mult.fromInstruction,
    Digit.fromInstruction,
  ];

  int set(List<int> value) {
    if (value.length > displayLength) throw Exception("too long");
    displayedValue.clear();
    displayedValue.addAll(value);
    return displayedValue.toInt;
  }

  List<int> setInt(int value) {
    displayedValue.clear();
    final digits = value.toString().split('');
    if (digits.length > displayLength) throw Exception("too long");
    for (final digit in digits) {
      displayedValue.add(int.parse(digit));
    }
    return displayedValue;
  }

  void stateFrom(String display) {
    final digits = display.split(",");
    if (digits.length > displayLength) throw Exception("too long");
    displayedValue.clear();
    for (final digit in digits) {
      displayedValue.add(int.parse(digit));
    }
  }

  MicroCalculator({List<int>? init}) {
    displayedValue = init ?? [0];
  }

  int applyAll(Iterable<Operation> ops) {
    reset();
    for (final op in ops) {
      op.apply(this);
    }
    return toInt;
  }

  int operator [](int index) {
    return displayedValue[index];
  }

  void add(int value) {
    if (length == displayLength) throw Exception("too long");
    displayedValue.add(value);
  }

  void reset({List<int> initValue = const []}) {
    displayedValue.clear();
    if (initValue.isEmpty) {
      displayedValue.add(0);
    } else {
      displayedValue.addAll(initValue);
    }
  }
}

abstract class Operation {
  const Operation();
  void apply(MicroCalculator c);
}

abstract class DigitOperation extends Operation {
  int get A;
  int? get B;
  const DigitOperation();

  @override
  bool operator ==(Object other) {
    return other is DigitOperation &&
        other.runtimeType == runtimeType &&
        A == other.A &&
        B == other.B;
  }

  @override
  int get hashCode => Object.hash(A, B, runtimeType);
}

abstract class FixedOperation extends Operation {
  String get rep;
  const FixedOperation();

  @override
  bool operator ==(Object other) {
    return other is FixedOperation &&
        other.runtimeType == runtimeType &&
        rep == other.rep;
  }

  @override
  int get hashCode => Object.hash(rep, runtimeType);
}

class OctalOperation extends FixedOperation {
  static RegExp get pattern => RegExp(r'\[oct\]');
  @override
  String get rep => "oct";
  const OctalOperation();

  @override
  void apply(MicroCalculator c) {
    int input = c.toInt;
    final List<int> output = [];
    int quotient = input;
    while (quotient > 0) {
      final remainder = quotient % 8;
      quotient = quotient ~/ 8;
      output.insert(0, remainder);
    }
    if (output.isEmpty) {
      output.add(0);
    }
    c.set(output);
  }

  static OctalOperation? fromInstruction(String instruction) {
    if (pattern.hasMatch(instruction)) return OctalOperation();
    return null;
  }

  @override
  String toString() => '[oct]';
}

class BackSpaceOperation extends FixedOperation {
  static RegExp get pattern => RegExp(r'\[bksp\]');
  @override
  String get rep => "bksp";

  @override
  void apply(MicroCalculator c) {
    if (c.length < 2) {
      c.set([0]);
      return;
    }
    c.displayedValue.removeAt(c.length - 1);
  }

  const BackSpaceOperation();

  static BackSpaceOperation? fromInstruction(String instruction) {
    if (pattern.hasMatch(instruction)) return BackSpaceOperation();
    return null;
  }

  @override
  String toString() => '[bksp]';
}

class Digit extends DigitOperation {
  static RegExp get pattern => RegExp(r'\[(\d+)\]');
  @override
  final int A;
  @override
  int? get B => null;

  const Digit(this.A);

  @override
  void apply(MicroCalculator c) {
    if (c.length == 1 && c[0] == 0) {
      c.set([A]);
      return;
    }
    c.add(A);
  }

  static Digit? fromInstruction(String instruction) {
    final matches = pattern.firstMatch(instruction);
    if (matches != null) {
      return Digit(int.parse(matches.group(1)!));
    }
    return null;
  }

  @override
  String toString() => '[$A]';
}

class Replace extends DigitOperation {
  static RegExp get pattern => RegExp(r'\[(\d+)->(\d+)\]');
  @override
  final int A;
  @override
  final int B;

  const Replace(this.A, this.B);

  @override
  void apply(MicroCalculator c) {
    if (c.displayedValue.contains(A)) {
      final List<int> replacement = [];
      for (int i in c.displayedValue) {
        replacement.add(i == A ? B : i);
      }
      c.set(replacement);
    }
  }

  static Replace? fromInstruction(String instruction) {
    final matches = pattern.firstMatch(instruction);
    if (matches != null) {
      return Replace(
        int.parse(matches.group(1)!),
        int.parse(matches.group(2)!),
      );
    }
    return null;
  }

  @override
  String toString() => '[$A->$B]';
}

class Mult extends DigitOperation {
  static RegExp get pattern => RegExp(r'\[\*(\d+)\]');
  @override
  final int A;
  @override
  int? get B => null;

  const Mult(this.A);

  @override
  void apply(MicroCalculator c) {
    final int output = c.toInt * A;
    c.setInt(output);
  }

  static Mult? fromInstruction(String instruction) {
    final matches = pattern.firstMatch(instruction);
    if (matches != null) {
      return Mult(int.parse(matches.group(1)!));
    }
    return null;
  }

  @override
  String toString() => '[*$A]';
}

class Div extends DigitOperation {
  static RegExp get pattern => RegExp(r'\[/(\d+)\]');
  @override
  final int A;
  @override
  int? get B => null;

  const Div(this.A);

  @override
  void apply(MicroCalculator c) {
    final int output = (c.toInt / A).floor();
    c.setInt(output);
  }

  static Div? fromInstruction(String instruction) {
    final matches = pattern.firstMatch(instruction);
    if (matches != null) {
      return Div(int.parse(matches.group(1)!));
    }
    return null;
  }

  @override
  String toString() => '[/$A]';
}

class Day5 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/5

  Day5() : super(5, 2026);

  late final List<Operation> ops;
  final List<Operation> digitOps = [];
  final Set<int> values = {0};
  final mc = MicroCalculator();
  final Set<String> visited = {};
  final Map<String, List<int>> visitedMap = {};

  Operation match(String instruction) {
    for (final matcher in MicroCalculator.operationTypes) {
      final op = matcher(instruction);
      if (op != null) {
        return op;
      }
    }

    throw Exception("No match for $instruction");
  }

  void enumerateOps({int maxOps = 3}) {
    if (maxOps == 0) {
      _op2();
    } else {
      _op([], 0, maxOps);
    }
  }

  void _op2() {
    bool updated = true;
    while (updated) {
      updated = false;
      for (final v in visited.toList(growable: false)) {
        final c = MicroCalculator();
        for (final op in ops) {
          c.reset(initValue: List.of(visitedMap[v]!));
          try {
            op.apply(c);
          } catch (e) {
            continue;
          }

          final d = c.display;
          if (visited.contains(d)) {
            continue;
          }
          visited.add(d);
          visitedMap[d] = List.of(c.displayedValue, growable: false);
          values.add(c.toInt);
          updated = true;
        }
      }
    }
  }

  void _op(List<Operation> o, int depth, int maxDepth) {
    if (maxDepth > 0 && depth >= maxDepth) return;

    if (depth == 0) {
      for (final op in digitOps) {
        int result = 0;
        try {
          result = mc.applyAll([op]);
        } catch (e) {
          continue;
        }
        // print("${o.toString()} (${mc.applyAll(o)})");
        values.add(result);
        _op([op], depth + 1, maxDepth);
      }
      return;
    }
    //

    for (final op in ops) {
      if (depth == 1 && op is BackSpaceOperation) continue;
      final o2 = o + [op];
      int result = 0;
      try {
        result = mc.applyAll(o2);
      } catch (e) {
        continue;
      }

      // print("${o2.toString()} ($result)");
      values.add(result);
      if (maxDepth > 0 && depth == maxDepth) continue;

      _op(o2, depth + 1, maxDepth);
    }
  }

  @override
  void parse(List<String> data, {int part = 1}) {
    if (data.length != 1) {
      throw ArgumentError('there should only be one line not ${data.length}');
    }
    final instructions = data[0].split(" ");
    ops = List<Operation>.generate(instructions.length, (i) {
      return match(instructions[i]);
    }, growable: false);

    final List<Operation> d = ops.whereType<Digit>().toList(growable: false);
    final List<Operation> r = ops
        .whereType<Replace>()
        .where((e) => e.A == 0)
        .toList(growable: false);
    digitOps.addAll(d);
    digitOps.addAll(r);

    for (final op in digitOps) {
      final v = mc.applyAll([op]);
      values.add(v);
      final d = mc.display;
      visited.add(d);
      visitedMap[d] = List.of(mc.displayedValue, growable: false);
    }
  }

  @override
  int solve(int part) {
    if (part == 1) {
      values.clear();
      enumerateOps(maxOps: 3);
      final v = values.toList();
      v.sort();
      return values.reduce((v, e) => v + e);
    }
    enumerateOps(maxOps: 0);
    final v = values.toList();
    v.sort();
    return values.reduce((v, e) => v + e);
  }
}
