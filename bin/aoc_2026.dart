import 'package:aoc_2026/util/aoc.dart';
import 'package:args/args.dart';

import 'package:aoc_2026/index.dart';

const String version = '0.0.1';

ArgParser buildParser() {
  return ArgParser()
    ..addFlag(
      'help',
      abbr: 'h',
      negatable: false,
      help: 'Print this usage information.',
    )
    ..addFlag(
      'verbose',
      abbr: 'v',
      negatable: false,
      help: 'Show additional command output.',
    )
    ..addOption('day', abbr: 'd', help: 'Which puzzle?', valueHelp: 'day')
    ..addFlag('version', negatable: false, help: 'Print the tool version.');
}

void printUsage(ArgParser argParser) {
  print('Usage: dart aoc_2026.dart <flags> [arguments]');
  print(argParser.usage);
}

void main(List<String> arguments) {
  final ArgParser argParser = buildParser();
  try {
    final ArgResults results = argParser.parse(arguments);
    bool verbose = false;

    // Process the parsed arguments.
    if (results.flag('help')) {
      printUsage(argParser);
      return;
    }
    if (results.flag('version')) {
      print('aoc_2026 version: $version');
      return;
    }
    if (results.flag('verbose')) {
      verbose = true;
    }

    if (results.wasParsed('day')) {
      final day = int.tryParse(results['day'] as String);
      if (day == null) {
        throw FormatException('Invalid day: ${results['day']}');
      }
      for (int part = 1; part <= getDay(day).parts; part++) {
        final puzzle = getDay(day);
        final dataLoader = DataLoader('data', puzzle);
        final rawData = dataLoader.loadRawData();
        puzzle.parse(rawData, part: part);

        final solution = puzzle.solve(part);
        print('Solution for day $day, part $part: $solution');
      }
    } else {
      throw FormatException('Missing required option: --day');
    }

    if (verbose) {
      print('[VERBOSE] All arguments: ${results.arguments}');
    }
  } on FormatException catch (e) {
    // Print usage information if an invalid argument was provided.
    print(e.message);
    print('');
    printUsage(argParser);
  }
}
