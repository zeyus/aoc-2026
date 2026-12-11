import 'package:aoc_2026/util/aoc.dart';

import 'days/day1.dart';
import 'days/day2.dart';
import 'days/day3.dart';
import 'days/day4.dart';
import 'days/day5.dart';
import 'days/day6.dart';
import 'days/day7.dart';
import 'days/day8.dart';
import 'days/day9.dart';
import 'days/day10.dart';
import 'days/day11.dart';

Puzzle getDay(int day) {
  switch (day) {
    case 1:
      return Day1();
    case 2:
      return Day2();
    case 3:
      return Day3();
    case 4:
      return Day4();
    case 5:
      return Day5();
    case 6:
      return Day6();
    case 7:
      return Day7();
    case 8:
      return Day8();
    case 9:
      return Day9();
    case 10:
      return Day10();
    case 11:
      return Day11();
    default:
      throw Exception('Puzzle for day $day is not implemented.');
  }
}
