import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:flutter_mind_map/src/algorithm/tree.dart';
import 'package:flutter_test/flutter_test.dart';

TreeGraph _buildSampleGraph({int depth1Count = 6, int depth2PerBranch = 4}) {
  final graph = TreeGraph();
  final root = TreeNode('root')..size = const Size(140, 80);
  graph.addNode(root);

  for (var i = 0; i < depth1Count; i++) {
    final l1 = TreeNode('l1_$i')
      ..size = Size(130 + (i % 3) * 30, 80 + (i % 2) * 20);
    graph.addNode(l1);
    graph.addEdge(root, l1);

    for (var j = 0; j < depth2PerBranch; j++) {
      final l2 = TreeNode('l2_${i}_$j')
        ..size = Size(120 + (j % 4) * 25, 75 + (j % 2) * 15);
      graph.addNode(l2);
      graph.addEdge(l1, l2);
    }
  }
  return graph;
}

void _assertNoOverlaps(List<TreeNode> nodes, String orientationName) {
  for (var i = 0; i < nodes.length; i++) {
    final a = nodes[i];
    final rectA = Rect.fromLTWH(a.x, a.y, a.width, a.height);
    for (var j = i + 1; j < nodes.length; j++) {
      final b = nodes[j];
      final rectB = Rect.fromLTWH(b.x, b.y, b.width, b.height);
      expect(
        rectA.overlaps(rectB),
        isFalse,
        reason:
            '[$orientationName] Node ${a.id} ($rectA) overlaps ${b.id} ($rectB)',
      );
    }
  }
}

void main() {
  group('TreeLayoutAlgorithm overlap-free layout', () {
    for (final orientation in TreeLayoutOrientation.values) {
      test('produces zero overlaps for ${orientation.name} with 31 nodes', () {
        final graph = _buildSampleGraph(depth1Count: 6, depth2PerBranch: 4);
        final config = TreeLayoutConfiguration()
          ..orientation = orientation
          ..levelSeparation = 120
          ..siblingSeparation = 110
          ..subtreeSeparation = 120;

        final algo = TreeLayoutAlgorithm(config);
        algo.run(graph, 100, 100);

        _assertNoOverlaps(graph.nodes, orientation.name);
      });
    }
  });

  group('MindMapController layoutMindMap', () {
    testWidgets('measures node sizes before layout and avoids element overlaps',
        (tester) async {
      final nodes = <MindMapNode>[
        MindMapNode(id: 'root', name: 'Central Topic'),
      ];
      final edges = <MindMapEdge>[];

      for (var i = 0; i < 6; i++) {
        final l1Id = 'l1_$i';
        nodes.add(MindMapNode(
          id: l1Id,
          name: 'Branch $i with a somewhat longer label',
          parentId: 'root',
        ));
        edges.add(MindMapEdge(sourceId: l1Id, destinationId: 'root'));

        for (var j = 0; j < 3; j++) {
          final l2Id = 'l2_${i}_$j';
          nodes.add(MindMapNode(
            id: l2Id,
            name: 'Leaf $i.$j',
            parentId: l1Id,
          ));
          edges.add(MindMapEdge(sourceId: l2Id, destinationId: l1Id));
        }
      }

      final controller = MindMapController(
        config: const MindMapConfig(
          orientation: TreeLayoutOrientation.centerOutward,
        ),
      );
      controller.init(
        MindMapData(nodes: nodes, edges: edges),
        const Size(1200, 800),
      );

      for (var i = 0; i < controller.elements.length; i++) {
        final a = controller.elements[i];
        final rectA = Rect.fromLTWH(
          a.position.dx,
          a.position.dy,
          a.size.width + a.iconSize,
          a.size.height + a.iconSize,
        );
        for (var j = i + 1; j < controller.elements.length; j++) {
          final b = controller.elements[j];
          final rectB = Rect.fromLTWH(
            b.position.dx,
            b.position.dy,
            b.size.width + b.iconSize,
            b.size.height + b.iconSize,
          );
          expect(
            rectA.overlaps(rectB),
            isFalse,
            reason: 'Element ${a.id} ($rectA) overlaps ${b.id} ($rectB)',
          );
        }
      }

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MindMap(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MindMap), findsOneWidget);
      expect(tester.takeException(), isNull);

      controller.dispose();
    });
  });
}
