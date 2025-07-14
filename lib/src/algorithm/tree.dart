import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';

class TreeGraph {
  final List<TreeNode> _nodes = [];
  final List<EdgeGraph> _edges = [];
  List<GraphObserver> graphObserver = [];

  List<TreeNode> get nodes => _nodes; //  List<Node> nodes = _nodes;
  List<EdgeGraph> get edges => _edges;

  int nodeCount() => _nodes.length;

  void addNode(TreeNode node) {
    // if (!_nodes.contains(node)) {
    _nodes.add(node);
    notifyGraphObserver();
    // }
  }

  void addNodes(List<TreeNode> nodes) => nodes.forEach((it) => addNode(it));

  void removeNode(TreeNode? node) {
    if (!_nodes.contains(node)) {
      return;
    }

    successorsOf(node).forEach((element) => removeNode(element));

    _nodes.remove(node);

    _edges
        .removeWhere((edge) => edge.source == node || edge.destination == node);

    notifyGraphObserver();
  }

  void removeNodes(List<TreeNode> nodes) =>
      nodes.forEach((it) => removeNode(it));

  EdgeGraph addEdge(
    TreeNode source,
    TreeNode destination,
  ) {
    final edge = EdgeGraph(source, destination);
    addEdgeS(edge);

    return edge;
  }

  void addEdgeS(EdgeGraph edge) {
    var sourceSet = false;
    var destinationSet = false;
    _nodes.forEach((node) {
      if (!sourceSet && node == edge.source) {
        edge.source = node;
        sourceSet = true;
      } else if (!destinationSet && node == edge.destination) {
        edge.destination = node;
        destinationSet = true;
      }
    });
    if (!sourceSet) {
      _nodes.add(edge.source);
    }
    if (!destinationSet) {
      _nodes.add(edge.destination);
    }

    if (!_edges.contains(edge)) {
      _edges.add(edge);
      notifyGraphObserver();
    }
  }

  void addEdges(List<EdgeGraph> edges) => edges.forEach((it) => addEdgeS(it));

  void removeEdge(EdgeGraph edge) => _edges.remove(edge);

  void removeEdges(List<EdgeGraph> edges) =>
      edges.forEach((it) => removeEdge(it));

  void removeEdgeFromPredecessor(TreeNode? predecessor, TreeNode? current) {
    _edges.removeWhere(
        (edge) => edge.source == predecessor && edge.destination == current);
  }

  bool hasNodes() => _nodes.isNotEmpty;

  EdgeGraph? getEdgeBetween(TreeNode source, TreeNode? destination) =>
      _edges.firstWhereOrNull((element) =>
          element.source == source && element.destination == destination);

  bool hasSuccessor(TreeNode? node) =>
      _edges.any((element) => element.source == node);

  List<TreeNode> successorsOf(TreeNode? node) =>
      getOutEdges(node!).map((e) => e.destination).toList();

  bool hasPredecessor(TreeNode node) =>
      _edges.any((element) => element.destination == node);

  List<TreeNode> predecessorsOf(TreeNode? node) =>
      getInEdges(node!).map((edge) => edge.source).toList();

  bool contains({TreeNode? node, EdgeGraph? edge}) =>
      node != null && _nodes.contains(node) ||
      edge != null && _edges.contains(edge);

//  bool contains(Edge edge) => _edges.contains(edge);

  TreeNode getNodeAtPosition(int position) {
    if (position < 0) {
//            throw IllegalArgumentException("position can't be negative")
    }

    final size = _nodes.length;
    if (position >= size) {
//            throw IndexOutOfBoundsException("Position: $position, Size: $size")
    }

    return _nodes[position];
  }

  TreeNode getNodeUsingId(String id) =>
      _nodes.firstWhere((element) => element.id == id);

  List<EdgeGraph> getOutEdges(TreeNode node) =>
      _edges.where((element) => element.source == node).toList();

  List<EdgeGraph> getInEdges(TreeNode node) =>
      _edges.where((element) => element.destination == node).toList();

  void notifyGraphObserver() => graphObserver.forEach((element) {
        element.notifyGraphInvalidated();
      });

  String toJson() {
    var jsonString = {
      'nodes': [..._nodes.map((e) => e.hashCode.toString())],
      'edges': [
        ..._edges.map((e) => {
              'from': e.source.hashCode.toString(),
              'to': e.destination.hashCode.toString()
            })
      ]
    };

    return json.encode(jsonString);
  }
}

class TreeNode {
  String id;

  TreeNode(this.id);

  Size size = Size(0, 0);

  Offset position = Offset(0, 0);

  double get height => size.height;

  double get width => size.width;

  double get x => position.dx;

  double get y => position.dy;

  int level = 0;

  set y(double value) {
    position = Offset(position.dx, value);
  }

  set x(double value) {
    position = Offset(value, position.dy);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TreeNode && hashCode == other.hashCode;

  @override
  int get hashCode {
    return id.hashCode;
  }

  @override
  String toString() {
    return 'Node{position: $position, key: $id, _size: $size}';
  }
}

class EdgeGraph {
  TreeNode source;
  TreeNode destination;

  Key? key;
  Paint? paint;

  EdgeGraph(this.source, this.destination, {this.key, this.paint});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EdgeGraph && hashCode == other.hashCode;

  @override
  int get hashCode => key?.hashCode ?? Object.hash(source, destination);
}

abstract class GraphObserver {
  void notifyGraphInvalidated();
}
