import 'package:aoc_2026/util/aoc.dart';

import 'dart:math';

// Day 3 was a mess, I changed rotation methods
// halfway trhgouht after struggling with the
// first method
class Location<T extends num> {
  final T x;
  final T y;

  const Location(this.x, this.y);

  // forward only
  Location offset(Location other) {
    return Location(other.x - x, other.y - y);
  }

  Set<Location> lastCorners(Square tlbr) {
    return <Location>{
      Location(tlbr.br.x, tlbr.tl.y),
      Location(tlbr.tl.x, tlbr.br.y),
    };
  }

  Location<int> round() {
    return Location<int>(x.round(), y.round());
  }

  Location operator +(Location other) {
    return Location(x + other.x, y + other.y);
  }

  @override
  bool operator ==(Object other) =>
      other is Location && x == other.x && y == other.y;

  @override
  int get hashCode => Object.hash(x, y);
}

class Square<T extends num> {
  final Location<T> tl;
  final Location<T> br;
  final int length;
  Set<Location<T>> get corners => {tl, tr, br, bl};
  Location<double> get center =>
      Location<double>((tl.x + br.x) / 2, (tl.y + br.y) / 2);
  Location<double> get halfDiagonal =>
      Location<double>((tl.x - br.x) / 2, (tl.y - br.y) / 2);
  Location<T> get tr => Location<T>(br.x, tl.y);
  Location<T> get bl => Location<T>(tl.x, br.y);
  Set<Location<T>> get trbl => <Location<T>>{tr, bl};

  Type typeOf<X>() => X;
  const Square(this.tl, this.br, this.length);

  Square zero() {
    if (typeOf<T>() == int) {
      return Square<int>(
        Location<int>(0, 0),
        Location<int>(length, length),
        length,
      );
    }
    return Square<double>(
      Location<double>(0.0, 0.0),
      Location<double>(length.toDouble(), length.toDouble()),
      length,
    );
  }

  Square<int> round() {
    return Square<int>(tl.round(), br.round(), length);
  }

  Square<int> rotate(double theta) {
    if (theta == 0) return round();
    final c = center;
    final hd = halfDiagonal;
    final double brX =
        ((br.x - c.x) * cos(theta) - (br.y - c.y) * sin(theta) + c.x);
    final double brY =
        ((br.x - c.x) * sin(theta) + (br.y - c.y) * cos(theta) + c.y);
    final double trX = c.x - hd.y;
    final double trY = c.y + hd.x;
    final double blX = c.x + hd.y;
    final double blY = c.y - hd.x;
    return RotatedSquare(
      tl.round(),
      Location<int>(brX.round(), brY.round()),
      length,
      theta,
      Location<int>(trX.round(), trY.round()),
      Location<int>(blX.round(), blY.round()),
    );
  }

  @override
  operator ==(Object other) =>
      other is Square && corners.intersection(other.corners).length == 4;

  @override
  int get hashCode => Object.hash(
    corners.elementAt(0),
    corners.elementAt(1),
    corners.elementAt(2),
    corners.elementAt(3),
  );
}

class Corners<T extends num> {
  final Location<T> c1;
  final Location<T> c2;
  final Location<T> c3;
  final Location<T> c4;

  const Corners(this.c1, this.c2, this.c3, this.c4);

  bool cornerLocation(Location c) {
    return c == c1 || c == c2 || c == c3 || c == c4;
  }

  @override
  operator ==(Object other) =>
      other is Corners &&
      cornerLocation(other.c1) &&
      cornerLocation(other.c2) &&
      cornerLocation(other.c3) &&
      cornerLocation(other.c4);

  @override
  int get hashCode => Object.hashAllUnordered([c1, c2, c3, c4]);
}

class RotatedSquare<T extends num> extends Square<T> {
  final double angle;
  @override
  final Location<T> tr;
  @override
  final Location<T> bl;

  const RotatedSquare(
    super.tl,
    super.br,
    super.length,
    this.angle,
    this.tr,
    this.bl,
  );
}

extension Matreex on List<List<bool>> {
  double get rotationAngle => -(360 / length) * pi / 180;
  bool operator [](Location<int> loc) {
    return this[loc.x][loc.y];
  }

  List<List<bool>> T() {
    return List.generate(length, (j) {
      return List.generate(length, (i) {
        return this[i][j];
      }, growable: false);
    }, growable: false);
  }

  bool bounded(Square s) {
    return !s.corners.any((Location l) {
      return l.x < 0 || l.x >= length || l.y < 0 || l.y >= length;
    });
  }

  Set<Square> rotations(Square s, Set<Location> trees) {
    double currentRotation = 0;
    final Set<Square> rots = {};
    while (-currentRotation * 180 / pi < 180) {
      final sr = s.rotate(currentRotation);
      if (bounded(sr) && sr.corners.intersection(trees).length == 4) {
        rots.add(sr);
      }
      currentRotation += rotationAngle;
    }
    return rots;
  }

  Set<Location> diagonalSearch(Location start) {
    int curX = start.x.round();
    int curY = start.y.round();
    final Set<Location> matches = {};
    while (curX < length - 1 && curY < length - 1) {
      curX += 1;
      curY += 1;
      if (this[curX][curY]) {
        matches.add(Location(curX, curY));
      }
    }
    return matches;
  }
}

class Day3 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/3
  final Set<Location<int>> trees = {};

  Day3() : super(3, 2026);

  late final List<List<bool>> matreex;
  final tree = '#';
  final ground = '.';
  late final int size;

  @override
  void parse(List<String> data, {int part = 1}) {
    if (data.isEmpty || data.length != data[0].length) {
      throw Exception('The tree grid is empty or not square');
    }
    size = data.length;
    matreex = List.generate(data.length, (i) {
      final column = data[i];
      return List.generate(data.length, (j) {
        if (column[j] == tree) {
          trees.add(Location(i, j));
          return true;
        } else if (column[j] == ground) {
          return false;
        } else {
          throw Exception(
            'What is this thing? [${column[j]}] it is not tree or ground',
          );
        }
      }, growable: false);
    }, growable: false);
  }

  @override
  int solve(int part) {
    int squareCount = 0;
    if (part == 1) {
      for (final tree in trees) {
        for (final option in matreex.diagonalSearch(tree)) {
          final Square s = Square(
            tree,
            option,
            option.round().x - tree.round().x,
          );
          if (trees.intersection(s.trbl).length == 2) {
            squareCount += 1;
          }
        }
      }
    } else {
      final Set<Corners> squares = {};
      // test from corner
      for (final c1 in trees) {
        for (int dx = 1; dx < matreex.length; dx++) {
          for (int dy = 0; dy < matreex.length; dy++) {
            final d = Location(dx, dy);
            final d2 = Location(d.y, -d.x);
            final c2 = c1 + d;
            if (!trees.contains(c2)) continue;
            final c3 = c2 + d2;
            if (!trees.contains(c3)) continue;
            final c4 = c1 + d2;
            if (!trees.contains(c4)) continue;
            final s = Corners(c1, c2, c3, c4);
            if (!squares.contains(s)) {
              squares.add(s);
            }
          }
        }
      }
      squareCount = squares.length;
    }
    return squareCount;
  }
}
