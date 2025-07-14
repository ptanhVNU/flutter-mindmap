/// A node in a tree.
/// parentId is null for the root node.
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:json_annotation/json_annotation.dart';

part 'mindmap_response.g.dart';

@JsonSerializable()
class NodeResponse {
  ///
  const NodeResponse({
    required this.id,
    required this.name,
    this.parentId,
    this.order,
    this.description,
  });

  /// The ID of the node.
  /// This ID should be unique across the entire tree.
  final String id;

  /// The name of the node.
  final String? name;

  /// The ID of the parent node. If this is a root node, this will be null.
  final String? parentId;

  // chỉ các node ở level 1 có order để phục vụ cho việc duyệt cây theo thứ tự
  final int? order;

  final String? description;

  factory NodeResponse.fromJson(Map<String, dynamic> json) =>
      _$NodeResponseFromJson(json);
  Map<String, dynamic> toJson() => _$NodeResponseToJson(this);
}

/// Edge between two nodes.
/// The direction is from the source to the destination.
@JsonSerializable()
class EdgeResponse {
  /// Create an edge between two nodes.
  const EdgeResponse({
    required this.sourceId,
    required this.destinationId,
  });

  /// sourceId is the ID of the source node.
  final String sourceId;

  /// destinationId is the ID of the destination node.
  final String destinationId;

  factory EdgeResponse.fromJson(Map<String, dynamic> json) =>
      _$EdgeResponseFromJson(json);
  Map<String, dynamic> toJson() => _$EdgeResponseToJson(this);
}

@JsonSerializable()
class MindmapResponse {
  final List<NodeResponse> nodes;
  final List<EdgeResponse> edges;

  const MindmapResponse({
    required this.nodes,
    required this.edges,
  });

  factory MindmapResponse.fromJson(Map<String, dynamic> json) =>
      _$MindmapResponseFromJson(json);
  Map<String, dynamic> toJson() => _$MindmapResponseToJson(this);

  // to MindMapData
  MindMapData toMindMapData() {
    return MindMapData(
      nodes: nodes
          .map(
            (node) => MindMapNode(
              id: node.id,
              name: node.name ?? "",
              parentId: node.parentId,
              order: node.order,
              description: node.description,
            ),
          )
          .toList(),
      edges: edges
          .map(
            (edge) => MindMapEdge(
              sourceId: edge.sourceId,
              destinationId: edge.destinationId,
            ),
          )
          .toList(),
    );
  }
}
