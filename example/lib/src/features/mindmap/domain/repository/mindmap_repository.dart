import 'package:example/src/constant.dart';
import 'package:example/src/features/mindmap/data/source/mindmap_local_data_source.dart';
import 'package:example/src/features/mindmap/data/source/mindmap_remote_data_source.dart';
import 'package:example/src/features/mindmap/domain/repository/mindmap_repository_impl.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:openai_dart/openai_dart.dart';

abstract interface class MindmapRepository {
  Future<MindMapData> createMindmap(String text);

  Future<bool> saveMindmap(
    String mindmapId,
    MindMapData mindmap,
  );

  Future<MindMapData?> getMindmap(String mindmapId);

  factory MindmapRepository.create() {
    final openAiClient = OpenAIClient(apiKey: openAIApiKey);

    return MindmapRepositoryImpl(
      remoteDataSource: MindmapRemoteDataSource.create(openAiClient),
      localDataSource: MindmapLocalDataSource.create(),
    );
  }
}
