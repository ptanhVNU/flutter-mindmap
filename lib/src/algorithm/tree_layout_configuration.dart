/// Orientation options for the BuchheimWalker tree layout algorithm
enum TreeLayoutOrientation {
  /// Nodes flow from top to bottom
  topBottom,

  /// Nodes flow from bottom to top
  bottomTop,

  /// Nodes flow from left to right
  leftRight,

  /// Nodes flow from right to left
  rightLeft,

  /// Nodes flow outward from center
  centerOutward,

  /// Nodes flow in four directions from center
  fourWay,
}

/// Configuration options for the BuchheimWalker tree layout algorithm
/// This class allows you to customize the layout of the tree by adjusting
/// parameters such as sibling separation, level separation, subtree separation,
/// and orientation.
///
/// The Buchheim-Walker algorithm is a tree layout algorithm that arranges
/// nodes in a tree structure in a way that minimizes edge crossings and
/// maintains a clear hierarchy. It is commonly used in graph visualization
/// and diagramming applications.
class TreeLayoutConfiguration {
  /// The distance between sibling nodes
  /// Default value is 100
  /// This value is used to determine the horizontal distance between sibling nodes
  /// in the tree layout. It is used to calculate the x-coordinate of each node
  /// based on its parent's x-coordinate and the sibling separation value.
  int siblingSeparation = DEFAULT_SIBLING_SEPARATION;

  /// The distance between levels of the tree
  /// Default value is 100
  /// This value is used to determine the vertical distance between levels of the
  /// tree layout. It is used to calculate the y-coordinate of each node based
  /// on its parent's y-coordinate and the level separation value.
  /// It is also used to determine the vertical distance between nodes in the
  /// same level of the tree layout.
  int levelSeparation = DEFAULT_LEVEL_SEPARATION;

  /// The distance between subtrees
  /// Default value is 100
  /// This value is used to determine the horizontal distance between subtrees
  /// in the tree layout. It is used to calculate the x-coordinate of each node
  /// based on its parent's x-coordinate and the subtree separation value.
  /// It is also used to determine the horizontal distance between nodes in
  /// different subtrees of the tree layout.
  int subtreeSeparation = DEFAULT_SUBTREE_SEPARATION;

  /// The orientation of the tree layout
  TreeLayoutOrientation orientation = DEFAULT_ORIENTATION;

  static const DEFAULT_SIBLING_SEPARATION = 100;
  static const DEFAULT_SUBTREE_SEPARATION = 100;
  static const DEFAULT_LEVEL_SEPARATION = 100;
  static const DEFAULT_ORIENTATION = TreeLayoutOrientation.fourWay;

  int getSiblingSeparation() {
    return siblingSeparation;
  }

  int getLevelSeparation() {
    return levelSeparation;
  }

  int getSubtreeSeparation() {
    return subtreeSeparation;
  }
}
