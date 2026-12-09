import 'dart:collection';
import 'dart:typed_data';

import 'package:aoc_2026/util/aoc.dart';

typedef MainboardResult = ({String design, int utime});

// Ascii codes:
// . = 46
// # = 35
// - = 45
// | = 124
// F = 70
// 7 = 55
// L = 76
// J = 74

enum TileType(
  final int charCode,
  final int bit,
  final Direction dir1,
  final Direction dir2,
  final int basePrintTime,
) {
  damaged(46, 0, Direction.zero, Direction.zero, 0),
  vertical(124, 1, Direction.up, Direction.down, 2),
  horizontal(45, 2, Direction.left, Direction.right, 3),
  tlcorner(70, 4, Direction.down, Direction.right, 5),
  trcorner(55, 8, Direction.down, Direction.left, 7),
  blcorner(76, 16, Direction.up, Direction.right, 11),
  brcorner(74, 32, Direction.up, Direction.left, 13),
  obstruction(35, 64, Direction.zero, Direction.zero, 0);

  String get char => String.fromCharCode(charCode);

  int get dirMask => dir1.bit | dir2.bit;

  int get initialCandidateMask => this == TileType.damaged
      ? TileType.vertical.bit |
            TileType.horizontal.bit |
            TileType.tlcorner.bit |
            TileType.trcorner.bit |
            TileType.blcorner.bit |
            TileType.brcorner.bit
      : bit;

  @override
  String toString() => char;
  static TileType fromCharCode(int charCode) {
    switch (charCode) {
      case 46:
        return TileType.damaged;
      case 35:
        return TileType.obstruction;
      case 124:
        return TileType.vertical;
      case 45:
        return TileType.horizontal;
      case 70:
        return TileType.tlcorner;
      case 55:
        return TileType.trcorner;
      case 76:
        return TileType.blcorner;
      case 74:
        return TileType.brcorner;
      default:
        throw ArgumentError('???: $charCode');
    }
  }

  int printTime(Coord c) {
    return basePrintTime * (1 + c.x * 1000 + c.y);
  }

  static TileType fromBit(int bit) {
    switch (bit) {
      case 0:
        return TileType.damaged;
      case 1:
        return TileType.vertical;
      case 2:
        return TileType.horizontal;
      case 4:
        return TileType.tlcorner;
      case 8:
        return TileType.trcorner;
      case 16:
        return TileType.blcorner;
      case 32:
        return TileType.brcorner;
      case 64:
        return TileType.obstruction;
      default:
        throw ArgumentError('???: $bit');
    }
  }

  static TileType fromChar(String char) {
    switch (char) {
      case '.':
        return TileType.damaged;
      case '#':
        return TileType.obstruction;
      case '-':
        return TileType.horizontal;
      case '|':
        return TileType.vertical;
      case 'F':
        return TileType.tlcorner;
      case '7':
        return TileType.trcorner;
      case 'L':
        return TileType.blcorner;
      case 'J':
        return TileType.brcorner;
      default:
        throw ArgumentError('???: $char');
    }
  }
}

enum Direction(final int bit, final int opposite) {
  zero(0, 0),
  up(1, 4),
  right(2, 8),
  down(4, 1),
  left(8, 2);

  int get dx {
    switch (this) {
      case Direction.right:
        return 1;
      case Direction.left:
        return -1;
      default:
        return 0;
    }
  }

  int get dy {
    switch (this) {
      case Direction.up:
        return -1;
      case Direction.down:
        return 1;
      default:
        return 0;
    }
  }

  int get candidateMask {
    switch (this) {
      case Direction.up:
        return TileType.vertical.bit |
            TileType.blcorner.bit |
            TileType.brcorner.bit;
      case Direction.right:
        return TileType.horizontal.bit |
            TileType.tlcorner.bit |
            TileType.blcorner.bit;
      case Direction.down:
        return TileType.vertical.bit |
            TileType.tlcorner.bit |
            TileType.trcorner.bit;
      case Direction.left:
        return TileType.horizontal.bit |
            TileType.trcorner.bit |
            TileType.brcorner.bit;
      default:
        return 0;
    }
  }
}

typedef Coord = ({int x, int y});

class Mainboard {
  final int w;
  final int h;

  final List<int> board;
  final List<int> candidates;

  // lookup table based on candidate -> direction mask AND
  static final Uint8List allCandidatesDirMask = Uint8List(128);
  // lookup table based on candidate -> direction mask OR
  final Uint8List someCandidatesDirMask = Uint8List(128);

  Mainboard(this.w, this.h, {List<int>? board})
    : board = board ?? Uint8List(w * h),
      candidates = Uint8List(w * h) {
    // build a lookup table for all candidate direction masks
    for (int i = 0; i <= 127; i++) {
      int andMask = 15; // 1111
      int orMask = 0;
      for (final tileType in TileType.values) {
        if (tileType.bit == 0) continue;
        if ((i & tileType.bit) != 0) {
          andMask &= tileType.dirMask;
          orMask |= tileType.dirMask;
        }
      }
      allCandidatesDirMask[i] = andMask;
      someCandidatesDirMask[i] = orMask;
    }
  }

  int get(int x, int y) => board[index(x, y)];

  int index(int x, int y) => y * w + x;

  int? indexSafe(int x, int y) {
    if (x < 0 || x >= w || y < 0 || y >= h) return null;
    return index(x, y);
  }

  void set(int x, int y, TileType t) {
    final int i = index(x, y);
    board[i] = t.bit;
    candidates[i] = t.initialCandidateMask;
  }

  bool isTopEdge(int x, int y) => y == 0;
  bool isBottomEdge(int x, int y) => y == h - 1;
  bool isLeftEdge(int x, int y) => x == 0;
  bool isRightEdge(int x, int y) => x == w - 1;

  bool isEdge(int x, int y) =>
      isTopEdge(x, y) ||
      isBottomEdge(x, y) ||
      isLeftEdge(x, y) ||
      isRightEdge(x, y);

  bool neighbourScan(Coord c, int candidateMask) {
    int updatedCandidates = candidateMask;
    for (final d in Direction.values) {
      if (d == Direction.zero) continue;
      final int nx = c.x + d.dx;
      final int ny = c.y + d.dy;
      final int? nIndex = indexSafe(nx, ny);
      if (nIndex == null) {
        updatedCandidates &= ~d.candidateMask;
        continue;
      }
      final int nTileCandidateMask = candidates[nIndex];
      // no candidates have a connection
      if (someCandidatesDirMask[nTileCandidateMask] & d.opposite == 0) {
        updatedCandidates &= ~d.candidateMask;
        continue;
        // all candidates have a connection
      } else if (allCandidatesDirMask[nTileCandidateMask] & d.opposite != 0) {
        updatedCandidates &= d.candidateMask;
        continue;
      }
    }
    if (updatedCandidates == 0) {
      throw Exception('no candidates left at $c (bad logicx?)');
    }
    if (updatedCandidates != candidateMask) {
      final int idx = index(c.x, c.y);
      candidates[idx] = updatedCandidates;
      if (updatedCandidates & (updatedCandidates - 1) == 0) {
        // only one candidate left, update the board
        final int tileBit = updatedCandidates;
        board[idx] = tileBit;
      }
      return true;
    }
    return false;
  }

  String printBoard() {
    final StringBuffer sb = StringBuffer();
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final int tileBit = get(x, y);
        final TileType tileType = TileType.fromBit(tileBit);
        sb.write(tileType.char);
      }
      if (y < h - 1) {
        sb.writeln();
      }
    }
    return sb.toString();
  }

  void process() {
    Queue<Coord> queue = Queue();
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final int idx = index(x, y);
        if (board[idx] == 0) {
          queue.add((x: x, y: y));
        }
      }
    }
    while (queue.isNotEmpty) {
      final Coord c = queue.removeFirst();
      final int candidateMask = candidates[index(c.x, c.y)];
      final bool updated = neighbourScan(c, candidateMask);
      if (updated) {
        for (final d in Direction.values) {
          if (d == Direction.zero) continue;
          final int nx = c.x + d.dx;
          final int ny = c.y + d.dy;
          final int? nIndex = indexSafe(nx, ny);
          if (nIndex != null &&
              board[nIndex] == 0 &&
              board[nIndex] != TileType.obstruction.bit) {
            queue.add((x: nx, y: ny));
          }
        }
      }
    }
  }

  int get totalPrintTime {
    int total = 0;
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        final int tileBit = get(x, y);
        final TileType tileType = TileType.fromBit(tileBit);
        total += tileType.printTime((x: x, y: y));
      }
    }
    return total;
  }
}

class Day9 extends Puzzle<MainboardResult> {
  // https://adventofcode.com/2026/day/9
  Day9() : super(9, 2026);

  late final Mainboard mainboard;

  @override
  void parse(List<String> data, {int part = 1}) {
    final int height = data.length;
    final int width = data[0].trim().length;
    mainboard = Mainboard(width, height);
    for (final (i, line) in data.indexed) {
      for (int x = 0; x < width; x++) {
        final char = line[x];
        final tileType = TileType.fromChar(char);
        mainboard.set(x, i, tileType);
      }
    }
  }

  @override
  MainboardResult solve(int part) {
    if (part == 1) {
      mainboard.process();
      return (design: mainboard.printBoard(), utime: mainboard.totalPrintTime);
    }
    return (design: 'test', utime: 0);
  }
}
