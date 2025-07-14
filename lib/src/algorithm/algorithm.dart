import 'dart:ui';

import 'package:flutter_mind_map/src/algorithm/tree.dart';

abstract class Algorithm {
  /// Executes the algorithm.
  /// @param shiftY Shifts the y-coordinate origin
  /// @param shiftX Shifts the x-coordinate origin
  /// @return The size of the graph
  Size run(TreeGraph? graph, double shiftX, double shiftY);

  void setFocusedNode(TreeNode node);

  void init(TreeGraph? graph);

  void step(TreeGraph? graph);

  void setDimensions(double width, double height);
}
