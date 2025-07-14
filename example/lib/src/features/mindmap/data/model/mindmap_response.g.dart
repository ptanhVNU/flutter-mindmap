// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mindmap_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NodeResponse _$NodeResponseFromJson(Map<String, dynamic> json) => NodeResponse(
      id: json['id'] as String,
      name: json['name'] as String?,
      parentId: json['parent_id'] as String?,
      order: (json['order'] as num?)?.toInt(),
      description: json['description'] as String?,
    );

Map<String, dynamic> _$NodeResponseToJson(NodeResponse instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'parent_id': instance.parentId,
      'order': instance.order,
      'description': instance.description,
    };

EdgeResponse _$EdgeResponseFromJson(Map<String, dynamic> json) => EdgeResponse(
      sourceId: json['source_id'] as String,
      destinationId: json['destination_id'] as String,
    );

Map<String, dynamic> _$EdgeResponseToJson(EdgeResponse instance) =>
    <String, dynamic>{
      'source_id': instance.sourceId,
      'destination_id': instance.destinationId,
    };

MindmapResponse _$MindmapResponseFromJson(Map<String, dynamic> json) =>
    MindmapResponse(
      nodes: (json['nodes'] as List<dynamic>)
          .map((e) => NodeResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      edges: (json['edges'] as List<dynamic>)
          .map((e) => EdgeResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$MindmapResponseToJson(MindmapResponse instance) =>
    <String, dynamic>{
      'nodes': instance.nodes,
      'edges': instance.edges,
    };
