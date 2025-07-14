import 'package:flutter_mind_map/src/algorithm/tree.dart';

class BuchheimWalkerNodeData {
  TreeNode? ancestor;
  TreeNode? thread;
  int number = 0;
  int depth = 0;
  double prelim = 0.toDouble();
  double modifier = 0.toDouble();
  double shift = 0.toDouble();
  double change = 0.toDouble();
  List<TreeNode> predecessorNodes = [];
  List<TreeNode> successorNodes = [];
}
