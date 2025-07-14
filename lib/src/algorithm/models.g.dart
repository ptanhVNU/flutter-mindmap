// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MindMapNode _$MindMapNodeFromJson(Map<String, dynamic> json) => MindMapNode(
      id: json['id'] as String,
      name: json['name'] as String,
      parentId: json['parent_id'] as String?,
      position: json['position'] == null
          ? null
          : MindMapNodePosition.fromJson(
              json['position'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$MindMapNodeToJson(MindMapNode instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'parent_id': instance.parentId,
      'position': instance.position,
    };

MindMapNodePosition _$MindMapNodePositionFromJson(Map<String, dynamic> json) =>
    MindMapNodePosition(
      level: (json['level'] as num).toInt(),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
    );

Map<String, dynamic> _$MindMapNodePositionToJson(
        MindMapNodePosition instance) =>
    <String, dynamic>{
      'level': instance.level,
      'x': instance.x,
      'y': instance.y,
    };

MindMapEdge _$MindMapEdgeFromJson(Map<String, dynamic> json) => MindMapEdge(
      sourceId: json['source_id'] as String,
      destinationId: json['destination_id'] as String,
    );

Map<String, dynamic> _$MindMapEdgeToJson(MindMapEdge instance) =>
    <String, dynamic>{
      'source_id': instance.sourceId,
      'destination_id': instance.destinationId,
    };

MindMapData _$MindMapDataFromJson(Map<String, dynamic> json) => MindMapData(
      nodes: (json['nodes'] as List<dynamic>)
          .map((e) => MindMapNode.fromJson(e as Map<String, dynamic>))
          .toList(),
      edges: (json['edges'] as List<dynamic>)
          .map((e) => MindMapEdge.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MindMapDataToJson(MindMapData instance) =>
    <String, dynamic>{
      'nodes': instance.nodes,
      'edges': instance.edges,
    };
