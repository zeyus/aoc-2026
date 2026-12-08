import 'package:aoc_2026/util/aoc.dart';

typedef Pointer = (int, int);

sealed class LocationDef {}

class KnownLocation extends LocationDef {
  final String name;
  final Pointer position;

  KnownLocation(this.name, this.position);
}

class RelativeLocation extends LocationDef {
  final String name;
  final String ref;
  final Pointer delta;
  RelativeLocation(this.name, this.ref, this.delta);
}

class BetweenLocation extends LocationDef {
  final String name;
  final String loc1;
  final String loc2;
  BetweenLocation(this.name, this.loc1, this.loc2);
}

class Day7 extends Puzzle<int> {
  // https://adventofcode.com/2026/day/7
  final List<LocationDef> locations = [];
  final Map<String, Pointer> resolvedLocations = {};

  Day7() : super(7, 2026);

  @override
  void parse(List<String> data, {int part = 1}) {
    final loc = RegExp(r'(\w+) is at (\d+),(\d+)');
    final rel = RegExp(r'(\w+) is ([+-]\d+),([+-]\d+) from (\w+)');
    final between = RegExp(r'(\w+) is between (\w+) and (\w+)');

    for (final line in data) {
      final locMatch = loc.firstMatch(line);
      if (locMatch != null) {
        locations.add(
          KnownLocation(locMatch.group(1)!, (
            int.parse(locMatch.group(2)!),
            int.parse(locMatch.group(3)!),
          )),
        );
        continue;
      }
      final relMatch = rel.firstMatch(line);
      if (relMatch != null) {
        locations.add(
          RelativeLocation(relMatch.group(1)!, relMatch.group(4)!, (
            int.parse(relMatch.group(2)!),
            int.parse(relMatch.group(3)!),
          )),
        );
        continue;
      }
      final betweenMatch = between.firstMatch(line);
      if (betweenMatch != null) {
        locations.add(
          BetweenLocation(
            betweenMatch.group(1)!,
            betweenMatch.group(2)!,
            betweenMatch.group(3)!,
          ),
        );
        continue;
      }
    }

    bool updated = true;
    while (updated) {
      updated = false;
      for (final loc in locations) {
        switch (loc.runtimeType) {
          case KnownLocation:
            final known = loc as KnownLocation;
            if (!resolvedLocations.containsKey(known.name)) {
              resolvedLocations[known.name] = known.position;
              updated = true;
            }
            break;
          case RelativeLocation:
            final rel = loc as RelativeLocation;
            if (resolvedLocations.containsKey(rel.ref) &&
                !resolvedLocations.containsKey(rel.name)) {
              final refPos = resolvedLocations[rel.ref]!;
              resolvedLocations[rel.name] = (
                refPos.$1 + rel.delta.$1,
                refPos.$2 + rel.delta.$2,
              );
              updated = true;
            }
            break;
          case BetweenLocation:
            final between = loc as BetweenLocation;
            if (resolvedLocations.containsKey(between.loc1) &&
                resolvedLocations.containsKey(between.loc2) &&
                !resolvedLocations.containsKey(between.name)) {
              final pos1 = resolvedLocations[between.loc1]!;
              final pos2 = resolvedLocations[between.loc2]!;
              resolvedLocations[between.name] = (
                (pos1.$1 + pos2.$1) ~/ 2,
                (pos1.$2 + pos2.$2) ~/ 2,
              );
              updated = true;
            }
            break;
        }
      }
    }
  }

  @override
  int solve(int part) {
    if (part == 1) {
      final shovel = resolvedLocations['SHOVEL'];
      if (shovel == null) {
        throw StateError('SHOVEL location is not defined');
      }
      print('SHOVEL is at ($shovel)');
      return 1;
    }

    return 1;
  }
}
