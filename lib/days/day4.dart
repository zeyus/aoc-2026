import 'dart:math';

import 'package:collection/collection.dart';

import 'package:aoc_2026/util/aoc.dart';

class Day4 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/4
  late final List<List<int>> codes;

  late final List<Set<int>> codeChars;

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
  void parse(List<String> data) {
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
    }, growable: false);
    codeChars = uniques.toList(growable: false);
  }

  int findShortestSequence(int row) {
    final Set<int> choices = codeChars[row];
    final bool knownStart = codes[row][0] != 0;
    final int maxLength = codes[row].length;
    // not including gaps, it's impossible
    // for the length to be less than the number
    // of unique instructions. or 1
    final int minLength = max(
      codeChars[row].length - (choices.contains(codeMap['?']) ? 1 : 0),
      1,
    );
    // handle easy cases first :)
    if (choices.length == 1) {
      // either it's all one letter
      // or all ????, either case,
      // only 1 instruction is required
      return 1;
    }
    // no ?, we can still potentially
    // reduce
    if (!choices.contains(codeMap['?'])) {
      // no way to reduce it
      // this case is super unlikely
      // but possible, e.g. 'bgr'
      if (choices.length == maxLength) {
        return maxLength;
      }
      int candidate = 0;
      for (
        int i = minLength;
        i < maxLength && maxLength - i >= minLength;
        i++
      ) {
        final a = codes[row].sublist(i);
        final b = codes[row].sublist(0, maxLength - i);
        if (ListEquality().equals(a, b)) {
          candidate = maxLength - i;
          print("match $candidate");
          for (int j = (a.length / 2).floor(); j >= minLength; j--) {
            print(j);
            final c = a.sublist(a.length - j);
            final d = a.sublist(0, j);
            if (ListEquality().equals(c, d)) {
              return candidate - j;
            }
            // if it's shifted then it's also correct
            for (int k = 1; k < j; k++) {
              bool mismatch = false;
              for (int l = 0; l < j; l++) {
                if (c[l] != d[(l + k) % j]) {
                  mismatch = true;
                  break;
                }
              }
              if (!mismatch) {
                return candidate - j - k;
              }
            }
          }
        }
      }
      if (candidate == 0) {
        throw Exception('Something went very wrong, check your math');
      }
    }

    return -1;
  }

  @override
  int solve(int part) {
    if (part == 1) {}
    return 0;
  }
}
