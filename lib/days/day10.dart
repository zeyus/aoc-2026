import 'dart:collection';

import 'package:aoc_2026/util/aoc.dart';

typedef Loc = ({int x, int y});
typedef Step = ({Loc loc, int steps, List<Command> path});

typedef RobotResult = ({
  int id,
  String instruction,
  Loc start,
  Loc end,
  int steps,
  List<Command> path,
});

enum Command {
  up,
  down,
  left,
  right;

  Loc get delta {
    switch (this) {
      case Command.up:
        return (x: 0, y: -1);
      case Command.down:
        return (x: 0, y: 1);
      case Command.left:
        return (x: -1, y: 0);
      case Command.right:
        return (x: 1, y: 0);
    }
  }

  @override
  String toString() {
    switch (this) {
      case Command.up:
        return 'U';
      case Command.down:
        return 'D';
      case Command.left:
        return 'L';
      case Command.right:
        return 'R';
    }
  }
}

extension DirectionList on List<Command> {
  String toInstructionString() {
    return map((command) => command.toString()).join();
  }
}

// This matrix is column-major (maze[x][y])
// so we can easily find the column that
// splits the sub-mazes
class SuperMaze {
  final List<List<bool>> maze;
  final int width;
  final int height;
  final Set<Loc> robots = {};
  final Set<Loc> targets = {};
  final int id;

  SuperMaze(this.width, this.height, this.id, {List<List<bool>>? maze})
    : maze =
          maze ??
          List<List<bool>>.generate(
            width,
            (_) => List<bool>.filled(height, false, growable: false),
            growable: false,
          );

  SuperMaze.fromGrid(List<String> grid, this.id)
    : width = grid.first.length,
      height = grid.length,
      maze = List<List<bool>>.generate(
        grid.first.length,
        (_) => List<bool>.filled(grid.length, false, growable: false),
        growable: false,
      ) {
    for (final (y, line) in grid.indexed) {
      for (int x = 0; x < line.length; x++) {
        final char = line[x];
        if (char == '#') {
          maze[x][y] = true;
        } else if (char == '@') {
          addRobot((x: x, y: y));
        } else if (char == 'S') {
          addTarget((x: x, y: y));
        }
      }
    }
  }

  void addRobot(Loc loc) {
    robots.add(loc);
  }

  void addTarget(Loc loc) {
    targets.add(loc);
  }

  void addObstacle(Loc loc) {
    maze[loc.x][loc.y] = true;
  }

  List<Robot> getRobots() {
    final List<Robot> robotsList = [];
    final List<int> parts = dividers();
    for (int i = 0; i < parts.length - 1; i++) {
      final int startCol = parts[i];
      final int endCol = parts[i + 1];
      final List<List<bool>> robotMaze = subMaze(startCol, endCol);
      final Loc subRobot = robots.firstWhere(
        (loc) => loc.x >= startCol && loc.x < endCol,
        orElse: () => throw Exception('No robot found in sub-maze'),
      );
      final Loc subTarget = targets.firstWhere(
        (loc) => loc.x >= startCol && loc.x < endCol,
        orElse: () => throw Exception('No target found in sub-maze'),
      );

      // translate to sub-maze-local coordinates
      robotsList.add(
        Robot(
          (x: subRobot.x - startCol, y: subRobot.y),
          (x: subTarget.x - startCol, y: subTarget.y),
          robotMaze,
          id,
        ),
      );
    }

    return robotsList;
  }

  List<int> dividers() {
    final List<int> dividers = [];
    for (final (x, col) in maze.indexed) {
      if (col.every((cell) => cell)) {
        dividers.add(x);
      }
    }
    return dividers;
  }

  List<List<bool>> subMaze(int startCol, int endCol) {
    // shallow: columns are shared with the super maze
    return maze.sublist(startCol, endCol);
  }
}

class Robot {
  final Loc start;
  final Loc target;
  final List<List<bool>> maze;
  final int superMaze;

  Robot(this.start, this.target, this.maze, this.superMaze);

  Step? findPath() {
    final w = maze.length;
    final h = maze[0].length;
    if (maze[start.x][start.y] || maze[target.x][target.y]) {
      return null;
    }

    final Queue<Step> queue = Queue();
    final Set<Loc> visited = {};
    queue.add((loc: start, steps: 0, path: []));
    visited.add(start);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      if (current.loc == target) {
        return current;
      }

      for (final command in Command.values) {
        final delta = command.delta;
        final nextLoc = (
          x: current.loc.x + delta.x,
          y: current.loc.y + delta.y,
        );
        if (nextLoc.x < 0 ||
            nextLoc.x >= w ||
            nextLoc.y < 0 ||
            nextLoc.y >= h ||
            maze[nextLoc.x][nextLoc.y] ||
            visited.contains(nextLoc)) {
          continue;
        }
        visited.add(nextLoc);
        queue.add((
          loc: nextLoc,
          steps: current.steps + 1,
          path: [...current.path, command],
        ));
      }
    }

    return null; // No path
  }
}

class Day10 extends Puzzle<List<RobotResult>> {
  // https://adventofcode.com/2026/day/9
  Day10() : super(10, 2026);

  final List<SuperMaze> superMazes = [];

  @override
  void parse(List<String> data, {int part = 1}) {
    final RegExp mazeBoundary = RegExp(r'^#+$');
    int superMazeId = 0;
    List<String> currentMaze = [];
    bool inMaze = false;
    for (final line in data) {
      if (mazeBoundary.hasMatch(line)) {
        if (inMaze) {
          currentMaze.add(line);
          final superMaze = SuperMaze.fromGrid(currentMaze, superMazeId);
          superMazes.add(superMaze);
          superMazeId++;
          currentMaze = [];
        } else {
          currentMaze.add(line);
        }
        inMaze = !inMaze;
      } else if (inMaze) {
        currentMaze.add(line);
      }
      // otherwise it's a blank line, ignore
    }
  }

  @override
  List<RobotResult> solve(int part) {
    if (part == 1) {
      final List<RobotResult> results = [];
      final List<int> minSteps = [];
      for (final superMaze in superMazes) {
        int superMazeSteps = 0;
        final robots = superMaze.getRobots();
        for (final robot in robots) {
          final path = robot.findPath();
          if (path != null) {
            results.add((
              id: superMaze.id,
              instruction: path.path.toInstructionString(),
              start: robot.start,
              end: robot.target,
              steps: path.steps,
              path: path.path,
            ));
            superMazeSteps += path.steps;
          } else {
            results.add((
              id: superMaze.id,
              instruction: 'No path found',
              start: robot.start,
              end: robot.target,
              steps: -1,
              path: [],
            ));
          }
        }
        minSteps.add(superMazeSteps);
      }
      final int stepMult = minSteps.fold(1, (prev, element) => prev * element);
      print('Total steps product: $stepMult');
      return results;
    }
    return [];
  }
}
