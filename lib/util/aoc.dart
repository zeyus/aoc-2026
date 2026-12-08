import 'dart:io';

abstract class Puzzle<T> {
  final int day;
  final int year;
  final int parts;

  Puzzle(this.day, this.year, {this.parts = 2});
  void parse(List<String> data, {int part = 1});
  T solve(int part);
}

class DataLoader {
  final String basePath;
  final Puzzle puzzle;
  late final String dataFilePath;
  DataLoader(this.basePath, this.puzzle) {
    if (!Directory(basePath).existsSync()) {
      throw Exception('Base path does not exist: $basePath');
    }
    if (!File('$basePath/day${puzzle.day}.txt').existsSync()) {
      throw Exception('missing data: $basePath/day${puzzle.day}.txt');
    }
    dataFilePath = '$basePath/day${puzzle.day}.txt';
  }

  List<String> loadRawData() {
    return File(dataFilePath).readAsLinesSync();
  }
}
