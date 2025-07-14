import 'dart:convert';
import 'dart:developer';

import 'package:example/src/constant.dart';
import 'package:example/src/features/mindmap/data/model/mindmap_response.dart';
import 'package:example/src/features/mindmap/data/source/mindmap_remote_data_source.dart';

import 'package:openai_dart/openai_dart.dart';

class MindmapRemoteDataSourceImpl implements MindmapRemoteDataSource {
  final OpenAIClient openAIClient;

  const MindmapRemoteDataSourceImpl({
    required OpenAIClient openAIClient,
  }) : openAIClient = openAIClient;

  @override
  Future<MindmapResponse> createMindmap(String text) async {
    try {
      final response = await openAIClient.createChatCompletion(
        request: CreateChatCompletionRequest(
          model: ChatCompletionModel.modelId('gpt-4.1-nano'),
          messages: [
            ChatCompletionMessage.system(
              content: mindmapPrompt,
            ),
            ChatCompletionMessage.user(
              content: ChatCompletionUserMessageContent.string(text),
            ),
          ],
        ),
      );

      final content = response.choices.first.message.content ?? "";

      if (content.isEmpty) {
        // throw exception
        throw Exception("No content found in the response");
      }

      final json = jsonDecode(content);
      if (json is! Map<String, dynamic>) {
        // throw exception
        throw Exception("Invalid JSON format");
      }

      log("Mindmap JSON: $json");

      final mindMapData = MindmapResponse.fromJson(json);
      return mindMapData;
    } catch (e) {
      // Handle exceptions
      print('Error creating mindmap: $e');
      rethrow;
    }
  }
}
