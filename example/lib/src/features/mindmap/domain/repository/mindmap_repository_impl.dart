import 'package:example/src/features/mindmap/data/source/mindmap_local_data_source.dart';
import 'package:example/src/features/mindmap/data/source/mindmap_remote_data_source.dart';
import 'package:example/src/features/mindmap/domain/repository/mindmap_repository.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

class MindmapRepositoryImpl implements MindmapRepository {
  final MindmapRemoteDataSource mindmapRemoteDataSource;
  final MindmapLocalDataSource mindmapLocalDataSource;

  MindmapRepositoryImpl(
      {required MindmapRemoteDataSource remoteDataSource,
      required MindmapLocalDataSource localDataSource,
      r})
      : mindmapRemoteDataSource = remoteDataSource,
        mindmapLocalDataSource = localDataSource;

  @override
  Future<MindMapData> createMindmap(String text) async {
    try {
      final response = await mindmapRemoteDataSource.createMindmap(text);

      final data = response.toMindMapData();

      await mindmapLocalDataSource.saveMindmap("mindmap", data);

      return data;
    } catch (e) {
      return Future.error(e);
    }
  }

  @override
  Future<MindMapData?> getMindmap(String mindmapId) async {
    return mindmapLocalDataSource.getMindmap(mindmapId);
  }

  @override
  Future<bool> saveMindmap(String mindmapId, MindMapData mindmap) {
    return mindmapLocalDataSource.saveMindmap(mindmapId, mindmap);
  }
}
