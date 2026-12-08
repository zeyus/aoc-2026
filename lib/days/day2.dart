import 'dart:collection';

import 'package:aoc_2026/util/aoc.dart';

class Day2 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/2
  final List<String> _waypoints = List.unmodifiable([
    'r',
    'o',
    'y',
    'g',
    'b',
    'v',
  ]);
  late final Map<String, int> _waypointMap = {
    for (var i = 0; i < _waypoints.length; i++) _waypoints[i]: i,
  };

  // forward only
  late final List<List<int>> _forwardDistanceMatrix = List.generate(
    _waypointCount,
    (i) => List.generate(
      _waypointCount,
      (j) => (j == i)
          ? _waypoints.length
          : ((j >= i) ? (j - i) : (_waypoints.length - (i - j))),
      growable: false,
    ),
    growable: false,
  );

  late final List<int> _instructions = List.filled(
    _waypoints.length,
    0,
    growable: false,
  );
  late final Set<int> _remainingInstructions = {};
  late final int _waypointCount = _waypoints.length;

  late final UnmodifiableListView<int> program;
  late final UnmodifiableListView<int> maxProgram;

  Day2() : super(2, 2026);

  String waypoint(int index) {
    return _waypoints[index];
  }

  @override
  void parse(List<String> data, {int part = 1}) {
    if (data.length > 1) {
      throw ArgumentError(
        'The program should one line, instead it is ${data.length} lines',
      );
    }
    program = UnmodifiableListView(
      data.first
          .split('')
          .map((e) {
            final int index = _waypointMap[e]!;
            _instructions[index] += 1;
            return index;
          })
          .toList(growable: false),
    );

    for (var i = 0; i < _instructions.length; i++) {
      if (_instructions[i] > 0) {
        _remainingInstructions.add(i);
      }
    }

    // prefer starting at 0 (r), 6 steps
    int currentInstruction = 0;

    maxProgram = UnmodifiableListView(
      List.generate(_instructions.reduce((a, b) => a + b), (i) {
        while (!_remainingInstructions.contains(currentInstruction)) {
          currentInstruction = (currentInstruction - 1) % _waypointCount;
        }

        _instructions[currentInstruction] -= 1;
        if (_instructions[currentInstruction] == 0) {
          _remainingInstructions.remove(currentInstruction);
        }
        return currentInstruction;
      }, growable: false),
    );
  }

  @override
  int solve(int part) {
    int totalDistance = 0;
    final p = (part == 1) ? program : maxProgram;
    for (var i = 0; i < p.length - 1; i++) {
      final start = p[i];
      final end = p[i + 1];
      totalDistance += distanceTo(start, end);
    }
    // return with the initial distance included (assuming)
    // start at 0
    return totalDistance + distanceTo(0, p.first);
  }

  int distanceToString(String start, String end) {
    return distanceTo(_waypointMap[start]!, _waypointMap[end]!);
  }

  int distanceTo(int start, int end) {
    return _forwardDistanceMatrix[start][end];
  }
}
