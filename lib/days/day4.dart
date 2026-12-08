import 'dart:math';

import 'package:collection/collection.dart';

import 'package:aoc_2026/util/aoc.dart';

class Day4 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/4
  late final List<List<int>> codes;

  late final List<int> codesFlat;

  late final List<Set<int>> codeChars;
  late final Set<int> codeCharsFlat;

  final Map<String, int> codeMap = {
    '?': 0,
    'r': 1,
    'o': 2,
    'y': 3,
    'g': 4,
    'b': 5,
    'v': 6,
  };

  final Map<int, String> revCodeMap = {
    0: '?',
    1: 'r',
    2: 'o',
    3: 'y',
    4: 'g',
    5: 'b',
    6: 'v',
  };

  Day4() : super(4, 2026);

  @override
  void parse(List<String> data, {int part = 1}) {
    final List<Set<int>> uniques = [];
    codes = List<List<int>>.generate(data.length, (i) {
      final Set<int> chars = {};
      final String row = data[i];
      final cr = List<int>.generate(row.length, (j) {
        final c = codeMap[row[j]]!;
        chars.add(c);
        return c;
      }, growable: false);
      uniques.add(chars);
      return cr;
    });
    codeChars = uniques.toList(growable: false);
    codesFlat = codes.flattened.toList(growable: false);
    codeCharsFlat = codesFlat.toSet();
  }

  int sumSeqs({bool flat = false}) {
    if (flat) {
      return findShortestSequence(0, flat: true);
    }
    int total = 0;
    for (int i = 0; i < codes.length; i++) {
      final seqLength = findShortestSequence(i);
      total += seqLength;
    }
    return total;
  }

  int findShortestSequence(int row, {bool flat = false}) {
    final Set<int> choices = flat ? codeCharsFlat : codeChars[row];
    final int maxLength = flat ? codesFlat.length : codes[row].length;
    // not including gaps, it's impossible
    // for the length to be less than the number
    // of unique instructions. or 1
    final int minLength = max(
      choices.length - (choices.contains(codeMap['?']) ? 1 : 0),
      1,
    );
    // handle easy cases first :)
    if (choices.length == 1) {
      // either it's all one letter
      // or all ????, either case,
      // only 1 instruction is required
      return 1;
    }

    for (int i = minLength; i < maxLength; i++) {
      // make windows of length i
      // ignoring ?, we can make sure each instruction
      // appears in the same position
      final parts = flat ? codesFlat.slices(i) : codes[row].slices(i);
      bool allMatch = true;
      for (int j = 0; j < i; j++) {
        int? v;

        for (final part in parts) {
          if (j < part.length) {
            final int c = part[j];
            if (c == codeMap['?']) {
              continue;
            }
            if (v == null) {
              v = c;
            } else if (v != c) {
              allMatch = false;
              break;
            }
          }
        }
      }
      if (allMatch) {
        return i;
      }
    }

    return maxLength;
  }

  @override
  int solve(int part) {
    if (part == 1) {
      return sumSeqs();
    }
    return sumSeqs(flat: true);
  }
}
