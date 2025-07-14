/// A node in a tree.
/// parentId is null for the root node.
import 'package:json_annotation/json_annotation.dart';

part 'models.g.dart';

@JsonSerializable()
class MindMapNode {
  ///
  const MindMapNode({
    required this.id,
    required this.name,
    this.parentId,
    this.position,
    this.order,
    this.description,
  });

  /// The ID of the node.
  /// This ID should be unique across the entire tree.
  final String id;

  /// The name of the node.
  final String name;

  /// The ID of the parent node. If this is a root node, this will be null.
  final String? parentId;

  /// The position of the node in the tree.
  final MindMapNodePosition? position;

  // chỉ các node ở level 1 có order để phục vụ cho việc duyệt cây theo thứ tự
  final int? order;

  final String? description;

  factory MindMapNode.fromJson(Map<String, dynamic> json) =>
      _$MindMapNodeFromJson(json);
  Map<String, dynamic> toJson() => _$MindMapNodeToJson(this);
}

/// position of the node in the tree
/// level is the depth of the node in the tree.
@JsonSerializable()
class MindMapNodePosition {
  const MindMapNodePosition({
    required this.level,
    required this.x,
    required this.y,
  });

  /// The depth of the node in the tree.
  final int level;

  final double x;
  final double y;

  factory MindMapNodePosition.fromJson(Map<String, dynamic> json) =>
      _$MindMapNodePositionFromJson(json);
  Map<String, dynamic> toJson() => _$MindMapNodePositionToJson(this);
}

/// Edge between two nodes.
/// The direction is from the source to the destination.
@JsonSerializable()
class MindMapEdge {
  /// Create an edge between two nodes.
  const MindMapEdge({
    required this.sourceId,
    required this.destinationId,
  });

  /// sourceId is the ID of the source node.
  final String sourceId;

  /// destinationId is the ID of the destination node.
  final String destinationId;

  factory MindMapEdge.fromJson(Map<String, dynamic> json) =>
      _$MindMapEdgeFromJson(json);
  Map<String, dynamic> toJson() => _$MindMapEdgeToJson(this);
}

@JsonSerializable()
class MindMapData {
  final List<MindMapNode> nodes;
  final List<MindMapEdge> edges;

  const MindMapData({
    required this.nodes,
    required this.edges,
  });

  factory MindMapData.fromJson(Map<String, dynamic> json) =>
      _$MindMapDataFromJson(json);
  Map<String, dynamic> toJson() => _$MindMapDataToJson(this);
}
