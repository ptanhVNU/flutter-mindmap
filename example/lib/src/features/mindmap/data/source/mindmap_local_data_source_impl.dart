import 'dart:convert';

import 'package:example/src/features/mindmap/data/source/mindmap_local_data_source.dart';
import 'package:flutter_mind_map/src/algorithm/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MindmapLocalDataSourceImpl implements MindmapLocalDataSource {
  @override
  Future<void> deleteMindmap(String mindmapId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final mindmapString = prefs.getString(mindmapId);

    if (mindmapString == null) {
      return Future.error('Mindmap not found');
    }

    await prefs.remove(mindmapId);
  }

  @override
  Future<MindMapData?> getMindmap(String mindmapId) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final mindmapString = prefs.getString(mindmapId);

    if (mindmapString == null) {
      return null;
    }

    final mindmapJson = jsonDecode(mindmapString);

    return MindMapData.fromJson(mindmapJson);
  }

  @override
  Future<bool> saveMindmap(String mindmapId, MindMapData mindmap) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final mindmapJson = mindmap.toJson();

    final mindmapString = jsonEncode(mindmapJson);

    return prefs.setString(mindmapId, mindmapString);
  }
}
