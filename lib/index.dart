import 'package:aoc_2026/util/aoc.dart';

import 'days/day1.dart';

Puzzle getDay(int day) {
  switch (day) {
    case 1:
      return Day1();
    default:
      throw Exception('Puzzle for day $day is not implemented.');
  }
}
