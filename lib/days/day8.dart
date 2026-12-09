import 'dart:typed_data';

import 'package:aoc_2026/util/aoc.dart';

class PasswordGenerator {
  final String seed;
  final int start;
  final int length;

  int get minLength => start + length - 1;
  int get seedLength => seed.length;
  Uint8List? buf;
  // final BytesBuilder bb = BytesBuilder(copy: false);

  PasswordGenerator(this.seed, this.start, this.length);

  String expandSeed({bool fullLength = true}) {
    int step = 1;
    if (fullLength) {
      buf = Uint8List(minLength);
    }
    for (final (i, c) in seed.codeUnits.indexed) {
      buf![i] = c;
    }
    int bbl = seedLength;
    while (bbl < minLength) {
      for (var i = 2 * step - 1; i >= step; i--) {
        buf![bbl] = buf![i - 1];
        bbl += 1;
        // adding this is correct
        // but doesn't match example
        if (bbl >= minLength) break;
      }
      step += 1;
      // print(String.fromCharCodes(buf));
    }

    return String.fromCharCodes(buf!, start - 1);
  }
}

class Day8 extends Puzzle<String> {
  // https://adventofcode.com/2026/day/8

  late final PasswordGenerator pg;

  Day8() : super(8, 2026);

  @override
  void parse(List<String> data, {int part = 1}) {
    if (data.length != 3) {
      throw ArgumentError('Only 3 lines expected, not ${data.length}');
    }
    final String seed = data[0].substring(6);
    final int start = int.parse(
      part == 1
          ? data[1].substring(16)
          : "100000000000000${data[1].substring(16)}",
    );
    final int length = int.parse(data[2].substring(17));
    pg = PasswordGenerator(seed, start, length);
  }

  @override
  String solve(int part) {
    if (part == 2) return pg.expandSeed(fullLength: false);
    return pg.expandSeed();
  }
}
