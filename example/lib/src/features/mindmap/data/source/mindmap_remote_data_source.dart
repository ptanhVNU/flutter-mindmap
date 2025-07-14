import 'package:example/src/features/mindmap/data/model/mindmap_response.dart';
import 'package:example/src/features/mindmap/data/source/mindmap_remote_data_source_impl.dart';

import 'package:openai_dart/openai_dart.dart';

abstract interface class MindmapRemoteDataSource {
  Future<MindmapResponse> createMindmap(String text);

  factory MindmapRemoteDataSource.create(OpenAIClient openAIClient) {
    return MindmapRemoteDataSourceImpl(openAIClient: openAIClient);
  }
}
