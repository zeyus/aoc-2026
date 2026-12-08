import 'package:aoc_2026/util/aoc.dart';

class Node {
  final int nodeId;
  final Set<Node> connections = {};
  // possibly, only known once all
  // nodes are parsed
  bool get isCorner => connections.length == 2;
  bool get isEdge => connections.length < 4;

  Node(this.nodeId, {Iterable<Node>? nodeConnections}) {
    if (nodeConnections != null) {
      for (final connection in nodeConnections) {
        connections.add(connection);
      }
    }
  }

  @override
  bool operator ==(Object other) => other is Node && other.nodeId == nodeId;

  @override
  int get hashCode => nodeId;

  @override
  String toString() {
    return "Node[$nodeId]";
  }
}

class TraceStep {
  final Node n;
  final int step;
  final Node? inDirection;

  const TraceStep(this.n, this.step, this.inDirection);
}

class Side {
  final List<TraceStep> steps;
  Node get c1 => steps.first.n;
  Node get c2 => steps.last.n;
  int get length => steps.length;
  int get centerIdx => (length / 2 - 1).round();
  TraceStep get center => steps[centerIdx];
  Node get centerNode => center.n;
  Node? get centerStep => center.inDirection;

  const Side(this.steps);
}

class Network {
  final Set<Node> nodes = {};
  final Map<Node, int> lengths = {};
  final List<Side> sides = [];
  final Set<Node> visited = {};
  Node? current;
  List<Node> get corners =>
      nodes.where((e) => e.isCorner).toList(growable: false);

  Node? crawl(Side s1, Side s2) {
    visited.add(s1.c1);
    visited.add(s1.centerNode);
    visited.add(s1.c2);
    visited.add(s2.c1);
    visited.add(s2.centerNode);
    visited.add(s2.c2);

    final s1c = s1.centerStep;
    final s2c = s2.centerStep;
    if (s2c == null || s1c == null) {
      throw Exception("wat?");
    }

    print(s1.length);
    print(s2.length);
    final targetDepth = s1.centerIdx;

    final s1Targets = _crawl(s1c, s1.centerNode, 1, targetDepth);
    final s2Targets = _crawl(s2c, s2.centerNode, 1, targetDepth);

    return s1Targets.intersection(s2Targets).firstOrNull;
  }

  Set<Node> _crawl(Node n, Node p, int depth, int targetDepth) {
    // print("$n, depth: $depth, targetDepth: $targetDepth");
    final Set<Node> targets = {};
    if (targetDepth == depth) {
      targets.add(n);
      return targets;
    } else if (depth > targetDepth) {
      // print("out of depth");
      return targets;
    }
    visited.add(n);
    for (final c in n.connections) {
      final commons = c.connections.intersection(p.connections);
      commons.remove(n);
      if (commons.isNotEmpty) continue;
      final t = _crawl(c, n, depth + 1, targetDepth);
      if (t.isNotEmpty) {
        targets.addAll(t);
      }
    }
    return targets;
  }

  void calcSideLength(Node n) {
    if (!n.isCorner) {
      throw Exception("this isn't a corner");
    }
    for (final c in n.connections) {
      final List<TraceStep> steps = length(c, n, 2, [TraceStep(n, 1, null)]);
      final Side s = Side(steps);
      sides.add(s);
      lengths[c] = steps.last.step;
    }
  }

  List<TraceStep> length(Node n, Node p, int current, List<TraceStep> steps) {
    Node? inDirection;
    Node? next;
    bool corner = false;
    for (final c in n.connections.where((e) => e != p)) {
      // print(
      //   "processing $n -> $c (c isEdge: ${c.isEdge}, c isCorner: ${c.isCorner})",
      // );
      // not an outside edge
      if (!c.isEdge) {
        inDirection = c;
        continue;
      }

      if (c.isCorner) {
        corner = true;
        next = c;
        continue;
      }
      next = c;
    }
    steps.add(TraceStep(n, current, inDirection));
    if (next != null) {
      if (corner) {
        steps.add(TraceStep(next, current + 1, null));
      } else {
        return length(next, n, current + 1, steps);
      }
    }
    return steps;
  }

  Node add(int id) {
    final Node n = Node(id);
    final Node? x = nodes.lookup(n);
    if (x == null) {
      nodes.add(n);
      return n;
    }
    return x;
  }
}

class Day6 extends Puzzle<int> {
  final Network net = Network();
  // https://adventofcode.com/2026/day/6
  Day6() : super(6, 2026);

  @override
  void parse(List<String> data, {int part = 1}) {
    for (final String instruction in data) {
      final nData = instruction.split('-');
      final nid = int.tryParse(nData[0]);
      if (nid == null) {
        throw Exception("${nData[0]} could not be parsed");
      }
      final Node n = net.add(nid);
      final connections = nData[1].split(',');
      for (final String c in connections) {
        final int? cid = int.tryParse(c);
        if (cid == null) {
          throw Exception(
            "${instruction.substring(2).split(',')} could not be parsed ($instruction)",
          );
        }
        final Node nc = net.add(cid);
        nc.connections.add(n);
        n.connections.add(nc);
      }
    }
  }

  @override
  int solve(int part) {
    if (part == 1) {
      net.calcSideLength(net.corners.first);
      final centerNode = net.crawl(net.sides.first, net.sides.last);
      print(net.sides.first);
      return centerNode != null ? centerNode.nodeId : -1;
    }
    return 0;
  }
}
