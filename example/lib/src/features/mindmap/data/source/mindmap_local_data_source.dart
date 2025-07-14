import 'package:example/src/features/mindmap/data/source/mindmap_local_data_source_impl.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

abstract interface class MindmapLocalDataSource {
  Future<bool> saveMindmap(
    String mindmapId,
    MindMapData mindmap,
  );

  Future<MindMapData?> getMindmap(String mindmapId);

  Future<void> deleteMindmap(String mindmapId);

  factory MindmapLocalDataSource.create() {
    return MindmapLocalDataSourceImpl();
  }
}
