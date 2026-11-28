import 'dart:math';
import 'dart:ui';

import 'package:flutter_mind_map/src/algorithm/algorithm.dart';
import 'package:flutter_mind_map/src/algorithm/tree_layout_configuration.dart';
import 'package:flutter_mind_map/src/algorithm/buchheim_walker_node_data.dart';
import 'package:flutter_mind_map/src/algorithm/tree.dart';

/// The [TreeLayoutAlgorithm] class implements the Buchheim-Walker algorithm
/// for tree layout.
/// It is used to calculate the layout of a tree structure in a 2D space.
/// The algorithm is based on the Buchheim-Walker algorithm, which is a
/// well-known algorithm for drawing trees in a hierarchical manner.
/// The algorithm computes the layout by performing a two-pass traversal
/// of the tree structure.
/// The first pass calculates the preliminary x-coordinates of the nodes,
/// while the second pass adjusts the coordinates to ensure that
/// the nodes are properly positioned and spaced.
/// The layout can be customized using the [TreeLayoutConfiguration] class,
/// which allows for different orientations and spacing between nodes.
/// The algorithm also provides methods for handling different orientations,
/// such as top-bottom, bottom-top, left-right, right-left, and center-outward.
/// The [TreeLayoutAlgorithm] class is used in conjunction with the
/// [TreeGraph] class, which represents the tree structure.
/// The algorithm is designed to work with the [TreeNode] and [TreeEdge]
/// classes, which represent the nodes and edges of the tree, respectively.
class TreeLayoutAlgorithm extends Algorithm {
  Map<TreeNode, BuchheimWalkerNodeData> nodeData = {};
  double minNodeHeight = double.infinity;
  double minNodeWidth = double.infinity;
  double maxNodeWidth = double.negativeInfinity;
  double maxNodeHeight = double.negativeInfinity;
  TreeLayoutConfiguration configuration;

  bool isVertical() {
    var orientation = configuration.orientation;
    return orientation == TreeLayoutOrientation.topBottom ||
        orientation == TreeLayoutOrientation.bottomTop ||
        orientation == TreeLayoutOrientation.centerOutward ||
        orientation == TreeLayoutOrientation.fourWay;
  }

  bool isFourWay() {
    return configuration.orientation == TreeLayoutOrientation.fourWay;
  }

  bool needReverseOrder() {
    var orientation = configuration.orientation;
    return orientation == TreeLayoutOrientation.bottomTop ||
        orientation == TreeLayoutOrientation.rightLeft;
  }

  bool isCenterOutward() {
    return configuration.orientation == TreeLayoutOrientation.centerOutward;
  }

  @override
  Size run(TreeGraph? graph, double shiftX, double shiftY) {
    nodeData.clear();
    initData(graph);
    var firstNode = getFirstNode(graph!);
    if (isCenterOutward()) {
      _layoutCenterOutward(graph, firstNode);
    } else if (isFourWay()) {
      _layoutFourWay(graph, firstNode);
    } else {
      firstWalk(graph, firstNode, 0, 0);
      secondWalk(graph, firstNode, 0.0);
      checkUnconnectedNotes(graph);
      positionNodes(graph);
    }

    resolveCollisions(graph);

    shiftCoordinates(graph, shiftX, shiftY);
    return calculateGraphSize(graph);
  }

  /// Subtree-aware radial layout: allocates disjoint angular wedges
  /// proportional to subtree weight with compact radial distances.
  void _layoutCenterOutward(TreeGraph graph, TreeNode root) {
    final weights = <TreeNode, double>{};
    double computeWeight(TreeNode node, int depth) {
      getNodeData(node)?.depth = depth;
      final children = successorsOf(node);
      if (children.isEmpty) {
        weights[node] = 1.0;
        return 1.0;
      }
      var sum = 0.0;
      for (final child in children) {
        sum += computeWeight(child, depth + 1);
      }
      // Sublinear compression prevents huge branches from starving small ones
      weights[node] = max(1.0, pow(sum, 0.75).toDouble());
      return weights[node]!;
    }

    computeWeight(root, 0);

    // Place root centered at origin
    root.position = Offset(-root.width / 2, -root.height / 2);

    void placeSubtree(
      TreeNode node,
      double startAngle,
      double endAngle,
      double parentRadius,
      int depth,
    ) {
      final children = successorsOf(node);
      if (children.isEmpty) return;

      final totalSpan = endAngle - startAngle;
      final totalWeight =
          children.fold<double>(0.0, (sum, c) => sum + (weights[c] ?? 1.0));
      var currentAngle = startAngle;

      for (var i = 0; i < children.length; i++) {
        final child = children[i];
        final childWeight = weights[child] ?? 1.0;

        // Blend equal share (35%) and subtree weight (65%) at depth 1
        // so single-leaf branches don't get squeezed into tiny wedges.
        final weightShare = childWeight / totalWeight;
        final equalShare = 1.0 / children.length;
        final share =
            depth == 1 ? (0.35 * equalShare + 0.65 * weightShare) : weightShare;

        final wedgeSpan = totalSpan * share;
        final midAngle = currentAngle + wedgeSpan / 2;

        // Radial extent of parent & child along midAngle
        final cosA = cos(midAngle).abs();
        final sinA = sin(midAngle).abs();
        final parentRadialHalf = (node.width * cosA + node.height * sinA) / 2;
        final childRadialHalf = (child.width * cosA + child.height * sinA) / 2;

        // Compact base radial step from parent
        final baseStep =
            parentRadialHalf + childRadialHalf + configuration.levelSeparation;
        var radius = parentRadius + baseStep;

        // Tangential size of child perpendicular to midAngle
        final childTangential = child.width * sinA + child.height * cosA;
        final neededChord = childTangential + 20.0;

        // Gently expand radius only if arc is too tight, capped to avoid huge jumps
        final effectiveWedge = max(wedgeSpan, 0.22);
        final idealRadiusForArc = neededChord / effectiveWedge;
        final maxAllowedRadius =
            parentRadius + baseStep + configuration.levelSeparation * 0.9;

        if (idealRadiusForArc > radius) {
          radius = min(idealRadiusForArc, maxAllowedRadius);
        }

        // For dense sibling groups, stagger alternate siblings slightly
        // instead of pushing the entire ring far outward.
        if (children.length >= 4 && idealRadiusForArc > maxAllowedRadius) {
          if (i.isOdd) {
            radius += min(child.height, child.width) * 0.75;
          }
        }

        final cx = radius * cos(midAngle);
        final cy = radius * sin(midAngle);
        child.position = Offset(cx - child.width / 2, cy - child.height / 2);

        placeSubtree(
          child,
          currentAngle,
          currentAngle + wedgeSpan,
          radius,
          depth + 1,
        );
        currentAngle += wedgeSpan;
      }
    }

    placeSubtree(root, -pi / 2, 3 * pi / 2, 0.0, 1);
  }

  /// Quadrant-balanced layout: partitions level-1 subtrees across 4 quadrants
  /// and reserves full subtree extents so branches never overlap.
  void _layoutFourWay(TreeGraph graph, TreeNode root) {
    void assignDepths(TreeNode node, int depth) {
      getNodeData(node)?.depth = depth;
      for (final child in successorsOf(node)) {
        assignDepths(child, depth + 1);
      }
    }

    assignDepths(root, 0);
    root.position = Offset(-root.width / 2, -root.height / 2);

    final level1 = successorsOf(root);
    if (level1.isEmpty) return;

    // 0: top (-y), 1: right (+x), 2: bottom (+y), 3: left (-x)
    final quadrants = List.generate(4, (_) => <TreeNode>[]);
    for (var i = 0; i < level1.length; i++) {
      quadrants[i % 4].add(level1[i]);
    }

    final spanCache = <TreeNode, double>{};
    double computeSpan(TreeNode node, bool horizontalSpread) {
      final children = successorsOf(node);
      final ownSpan = horizontalSpread ? node.width : node.height;
      if (children.isEmpty) {
        spanCache[node] = ownSpan;
        return ownSpan;
      }
      var childrenSpan = 0.0;
      for (var i = 0; i < children.length; i++) {
        childrenSpan += computeSpan(children[i], horizontalSpread);
        if (i > 0) childrenSpan += configuration.siblingSeparation * 0.5;
      }
      final total = max(ownSpan, childrenSpan);
      spanCache[node] = total;
      return total;
    }

    void placeBranch(
      TreeNode node,
      int quadrant,
      double centerAlongSpread,
      double depthOffset,
    ) {
      final horizontalSpread = quadrant == 0 || quadrant == 2;
      double cx;
      double cy;

      switch (quadrant) {
        case 0: // Top (-y)
          cx = centerAlongSpread;
          cy = -depthOffset - node.height / 2;
          break;
        case 1: // Right (+x)
          cx = depthOffset + node.width / 2;
          cy = centerAlongSpread;
          break;
        case 2: // Bottom (+y)
          cx = centerAlongSpread;
          cy = depthOffset + node.height / 2;
          break;
        case 3: // Left (-x)
        default:
          cx = -depthOffset - node.width / 2;
          cy = centerAlongSpread;
          break;
      }

      node.position = Offset(cx - node.width / 2, cy - node.height / 2);

      final children = successorsOf(node);
      if (children.isEmpty) return;

      final totalChildrenSpan = children.fold<double>(
            0.0,
            (sum, c) => sum + (spanCache[c] ?? 100.0),
          ) +
          (children.length - 1) * (configuration.siblingSeparation * 0.5);

      var cursor = centerAlongSpread - totalChildrenSpan / 2;
      final nodeDepthExtent = horizontalSpread ? node.height : node.width;
      final nextDepthOffset =
          depthOffset + nodeDepthExtent + configuration.levelSeparation;

      for (final child in children) {
        final childSpan = spanCache[child] ?? 100.0;
        final childCenter = cursor + childSpan / 2;
        placeBranch(child, quadrant, childCenter, nextDepthOffset);
        cursor += childSpan + configuration.siblingSeparation * 0.5;
      }
    }

    for (var q = 0; q < 4; q++) {
      final roots = quadrants[q];
      if (roots.isEmpty) continue;
      final horizontalSpread = q == 0 || q == 2;

      var totalSpan = 0.0;
      for (var i = 0; i < roots.length; i++) {
        totalSpan += computeSpan(roots[i], horizontalSpread);
        if (i > 0) totalSpan += configuration.subtreeSeparation * 0.6;
      }

      final rootDepthExtent = horizontalSpread ? root.height : root.width;
      final startDepthOffset =
          rootDepthExtent / 2 + configuration.levelSeparation;

      var cursor = -totalSpan / 2;
      for (final branchRoot in roots) {
        final branchSpan = spanCache[branchRoot] ?? 100.0;
        placeBranch(branchRoot, q, cursor + branchSpan / 2, startDepthOffset);
        cursor += branchSpan + configuration.subtreeSeparation * 0.6;
      }
    }
  }

  TreeNode getFirstNode(TreeGraph graph) =>
      graph.nodes.firstWhere((element) => !hasPredecessor(element));

  void checkUnconnectedNotes(TreeGraph graph) {
    graph.nodes.forEach((element) {
      if (getNodeData(element) == null) {
        // if (!kReleaseMode) {
        //   print('$element is not connected to primary ancestor');
        // }
      }
    });
  }

  int compare(int x, int y) {
    return x < y ? -1 : (x == y ? 0 : 1);
  }

  /// `firstWalk()` computes Preliminary-X-Coordinate and Mod of each node.
  ///
  void firstWalk(TreeGraph graph, TreeNode node, int depth, int number) {
    final nodeData = getNodeData(node)!;
    nodeData.depth = depth;
    nodeData.number = number;
    minNodeHeight = min(minNodeHeight, node.height);
    minNodeWidth = min(minNodeWidth, node.width);
    maxNodeWidth = max(maxNodeWidth, node.width);
    maxNodeHeight = max(maxNodeHeight, node.height);

    if (isLeaf(graph, node)) {
      // if the node has no left sibling, prelim(node) should be set to 0, but we don't have to set it
      // here, because it's already initialized with 0
      if (hasLeftSibling(graph, node)) {
        final leftSibling = getLeftSibling(graph, node);
        nodeData.prelim =
            getPrelim(leftSibling) + getSpacing(graph, leftSibling, node);
      }
    } else {
      final leftMost = getLeftMostChild(graph, node);
      final rightMost = getRightMostChild(graph, node);
      var defaultAncestor = leftMost;

      TreeNode? next = leftMost;
      var i = 1;
      while (next != null) {
        firstWalk(graph, next, depth + 1, i++);
        defaultAncestor = apportion(graph, next, defaultAncestor);

        next = getRightSibling(graph, next);
      }

      executeShifts(graph, node);

      var vertical = isVertical();
      var midPoint = 0.5 *
          ((getPrelim(leftMost) +
                  getPrelim(rightMost) +
                  (vertical ? rightMost!.width : rightMost!.height)) -
              (vertical ? node.width : node.height));

      if (hasLeftSibling(graph, node)) {
        final leftSibling = getLeftSibling(graph, node);
        nodeData.prelim =
            getPrelim(leftSibling) + getSpacing(graph, leftSibling, node);
        nodeData.modifier = nodeData.prelim - midPoint;
      } else {
        nodeData.prelim = midPoint;
      }
    }
  }

  /// `secondWalk()` uses caliculated prelim-x and mod to compute Final-X-Coordinate of each node.
  void secondWalk(TreeGraph graph, TreeNode node, double modifier) {
    var nodeData = getNodeData(node)!;
    var depth = nodeData.depth;

    if (configuration.orientation == TreeLayoutOrientation.fourWay) {
      // Bố trí tỏa ra 4 phía
      if (depth == 0) {
        // Root node ở giữa
        node.position = Offset(0, 0);
      } else {
        // Lấy node cha
        final parent = graph.predecessorsOf(node).first;
        final parentX = parent.x;
        final parentY = parent.y;

        // Lấy tất cả anh em của node hiện tại (nodes có cùng cha)
        final siblings = graph.successorsOf(parent);
        final nodeIndex = siblings.indexOf(node);
        final totalSiblings = siblings.length;

        // Tính khoảng cách giữa các cấp
        final levelDistance = configuration.levelSeparation;

        double x, y;

        if (depth == 1) {
          // Đối với node cấp 1 (con trực tiếp của root), chia làm 4 nhóm
          int quadrant = nodeIndex % 4; // 0: trên, 1: phải, 2: dưới, 3: trái

          // Tính số node trong mỗi quadrant
          int nodesPerQuadrant = (totalSiblings / 4).ceil();
          int indexInQuadrant = nodeIndex ~/ 4;

          // Khoảng cách giữa các node anh em
          int siblingSpacing = configuration.siblingSeparation;

          // Tính offset từ gốc dựa trên quadrant và index
          switch (quadrant) {
            case 0: // Nhóm trên
              x = (indexInQuadrant - (nodesPerQuadrant - 1) / 2) *
                  siblingSpacing;
              y = -levelDistance.toDouble();
              break;
            case 1: // Nhóm phải
              x = levelDistance.toDouble();
              y = (indexInQuadrant - (nodesPerQuadrant - 1) / 2) *
                  siblingSpacing;
              break;
            case 2: // Nhóm dưới
              x = (indexInQuadrant - (nodesPerQuadrant - 1) / 2) *
                  siblingSpacing;
              y = levelDistance.toDouble();
              break;
            case 3: // Nhóm trái
            default:
              x = -levelDistance.toDouble();
              y = (indexInQuadrant - (nodesPerQuadrant - 1) / 2) *
                  siblingSpacing;
              break;
          }
        } else {
          // Xác định node này thuộc quadrant nào dựa vào node cha
          int parentQuadrant;
          if (parent.y < -10)
            parentQuadrant = 0; // Trên
          else if (parent.x > 10)
            parentQuadrant = 1; // Phải
          else if (parent.y > 10)
            parentQuadrant = 2; // Dưới
          else
            parentQuadrant = 3; // Trái

          // Khoảng cách giữa các node anh em
          int siblingSpacing = configuration.siblingSeparation;

          // Tính offset từ vị trí cha dựa trên quadrant
          switch (parentQuadrant) {
            case 0: // Nhóm trên
              x = parentX +
                  (nodeIndex - (totalSiblings - 1) / 2) * siblingSpacing;
              y = parentY - levelDistance;
              break;
            case 1: // Nhóm phải
              x = parentX + levelDistance;
              y = parentY +
                  (nodeIndex - (totalSiblings - 1) / 2) * siblingSpacing;
              break;
            case 2: // Nhóm dưới
              x = parentX +
                  (nodeIndex - (totalSiblings - 1) / 2) * siblingSpacing;
              y = parentY + levelDistance;
              break;
            case 3: // Nhóm trái
            default:
              x = parentX - levelDistance;
              y = parentY +
                  (nodeIndex - (totalSiblings - 1) / 2) * siblingSpacing;
              break;
          }
        }

        node.position = Offset(x, y);
      }
    } else if (isCenterOutward()) {
      // Radial layout positioning
      if (depth == 0) {
        // Root node at center
        node.position = Offset(0, 0);
      } else {
        // Lấy node cha
        final parent = graph.predecessorsOf(node).first;
        final parentX = parent.x;
        final parentY = parent.y;

        // Lấy tất cả anh em của node hiện tại (nodes có cùng cha)
        final siblings = graph.successorsOf(parent);
        final nodeIndex = siblings.indexOf(node);
        final totalSiblings = siblings.length;

        // Tính bán kính và góc
        double radius;
        double angle;

        if (depth == 1) {
          // Đối với node level 1: phân bố đều quanh vòng tròn

          // Tính hệ số nhân dựa trên số lượng node level 1
          double multiplier;
          if (totalSiblings <= 4) {
            multiplier = 1.2;
          } else if (totalSiblings <= 8) {
            multiplier = 1.5;
          } else if (totalSiblings <= 16) {
            multiplier = 2.0;
          } else {
            // Với rất nhiều node, sử dụng logarithm để scale
            multiplier = 1.0 + log(totalSiblings) / log(4);
          }

          // Giới hạn tối đa của multiplier
          multiplier = min(multiplier, 3.0);

          // Tính bán kính
          final baseRadius = configuration.levelSeparation;
          radius = baseRadius * multiplier;

          // Phân bố đều quanh vòng tròn 360 độ, bắt đầu từ vị trí 12h (trên đầu)
          angle = (2 * pi * nodeIndex / totalSiblings) - (pi / 2);
        } else {
          // Đối với node level 2+: nằm trong phạm vi góc của node cha

          // Tính góc của node cha so với tâm
          double parentAngle = atan2(parentY, parentX);

          // Tính góc giữa node cha và các node con khác của node cha của node cha
          double sectorAngle = _calculateSectorAngle(graph, parent);

          // Điều chỉnh phạm vi góc dựa trên số lượng node con
          double angleRange =
              min(sectorAngle * 0.8, pi / max(1, sqrt(totalSiblings)));

          // Tính góc bắt đầu
          double startAngle = parentAngle - angleRange / 2;

          // Tính góc cho node hiện tại
          if (totalSiblings == 1) {
            angle = parentAngle; // Nếu chỉ có 1 con, đặt ở góc giữa
          } else {
            angle = startAngle + angleRange * nodeIndex / (totalSiblings - 1);
          }

          // Tính bán kính tăng dần theo độ sâu
          final baseRadius = configuration.levelSeparation;
          radius = baseRadius * depth * 1.2; // Nhân hệ số để tránh node quá gần
        }

        // Tính vị trí dựa trên góc và bán kính
        final x = parentX + radius * cos(angle);
        final y = parentY + radius * sin(angle);

        node.position = Offset(x, y);
      }
    } else {
      // Original positioning for other layouts
      var vertical = isVertical();
      node.position = Offset(
          (nodeData.prelim + modifier),
          (depth * (vertical ? minNodeHeight : minNodeWidth) +
                  depth * configuration.levelSeparation)
              .ceilToDouble());
    }

    graph.successorsOf(node).forEach((w) {
      secondWalk(graph, w, modifier + nodeData.modifier);
    });
  }

  Size calculateGraphSize(TreeGraph graph) {
    var left = double.infinity;
    var top = double.infinity;
    var right = double.negativeInfinity;
    var bottom = double.negativeInfinity;

    graph.nodes.forEach((node) {
      left = min(left, node.x);
      top = min(top, node.y);
      right = max(right, node.x + node.width);
      bottom = max(bottom, node.y + node.height);
    });

    return Size(right - left, bottom - top);
  }

  void executeShifts(TreeGraph graph, TreeNode node) {
    var shift = 0.0;
    var change = 0.0;

    var w = getRightMostChild(graph, node);
    while (w != null) {
      final nodeData = getNodeData(w) ?? BuchheimWalkerNodeData();

      nodeData.prelim = nodeData.prelim + shift;
      nodeData.modifier = nodeData.modifier + shift;
      change += nodeData.change;
      shift += nodeData.shift + change;

      w = getLeftSibling(graph, w);
    }
  }

  TreeNode apportion(TreeGraph graph, TreeNode node, TreeNode defaultAncestor) {
    var ancestor = defaultAncestor;
    if (hasLeftSibling(graph, node)) {
      var leftSibling = getLeftSibling(graph, node);
      TreeNode? vop = node;
      TreeNode? vom = getLeftMostChild(graph, graph.predecessorsOf(node).first);
      var sip = getModifier(node);

      var sop = getModifier(node);

      var sim = getModifier(leftSibling);

      var som = getModifier(vom);
      var nextRight = this.nextRight(graph, leftSibling);

      TreeNode? nextLeft;
      for (nextLeft = this.nextLeft(graph, node);
          nextRight != null && nextLeft != null;
          nextLeft = this.nextLeft(graph, nextLeft)) {
        vom = this.nextLeft(graph, vom);
        vop = this.nextRight(graph, vop);

        setAncestor(vop, node);
        var shift = getPrelim(nextRight) +
            sim -
            (getPrelim(nextLeft) + sip) +
            getSpacing(graph, nextRight, node);
        if (shift > 0) {
          moveSubtree(
              this.ancestor(graph, nextRight, node, ancestor), node, shift);
          sip += shift;
          sop += shift;
        }

        sim += getModifier(nextRight);
        sip += getModifier(nextLeft);

        som += getModifier(vom);
        sop += getModifier(vop);
        nextRight = this.nextRight(graph, nextRight);
      }

      if (nextRight != null && this.nextRight(graph, vop) == null) {
        setThread(vop, nextRight);
        setModifier(vop, getModifier(vop) + sim - sop);
      }

      if (nextLeft != null && this.nextLeft(graph, vom) == null) {
        setThread(vom, nextLeft);
        setModifier(vom, getModifier(vom) + sip - som);
        ancestor = node;
      }
    }

    return ancestor;
  }

  void setAncestor(TreeNode? v, TreeNode ancestor) {
    getNodeData(v)?.ancestor = ancestor;
  }

  void setModifier(TreeNode? v, double modifier) {
    getNodeData(v)?.modifier = modifier;
  }

  void setThread(TreeNode? v, TreeNode thread) {
    getNodeData(v)?.thread = thread;
  }

  double getPrelim(TreeNode? v) {
    return getNodeData(v)?.prelim ?? 0;
  }

  double getModifier(TreeNode? vip) {
    return getNodeData(vip)?.modifier ?? 0;
  }

  void moveSubtree(TreeNode? wm, TreeNode wp, double shift) {
    var wpNodeData = getNodeData(wp)!;
    var wmNodeData = getNodeData(wm)!;
    var subtrees = wpNodeData.number - wmNodeData.number;
    wpNodeData.change = (wpNodeData.change - shift / subtrees);
    wpNodeData.shift = (wpNodeData.shift + shift);
    wmNodeData.change = (wmNodeData.change + shift / subtrees);
    wpNodeData.prelim = (wpNodeData.prelim + shift);
    wpNodeData.modifier = (wpNodeData.modifier + shift);
  }

  TreeNode? ancestor(
      TreeGraph graph, TreeNode vim, TreeNode node, TreeNode defaultAncestor) {
    var vipNodeData = getNodeData(vim)!;
    return predecessorsOf(vipNodeData.ancestor).first ==
            predecessorsOf(node).first
        ? vipNodeData.ancestor
        : defaultAncestor;
  }

  TreeNode? nextRight(TreeGraph graph, TreeNode? node) {
    return graph.hasSuccessor(node)
        ? getRightMostChild(graph, node)
        : getNodeData(node)?.thread;
  }

  TreeNode? nextLeft(TreeGraph graph, TreeNode? node) {
    return hasSuccessor(node)
        ? getLeftMostChild(graph, node)
        : getNodeData(node)?.thread;
  }

  num getSpacing(TreeGraph graph, TreeNode? leftNode, TreeNode rightNode) {
    var separation = configuration.getSubtreeSeparation();
    if (isSibling(graph, leftNode, rightNode)) {
      separation = configuration.getSiblingSeparation();
    }

    num length = isVertical() ? leftNode!.width : leftNode!.height;

    return separation + length;
  }

  bool isSibling(TreeGraph graph, TreeNode? leftNode, TreeNode rightNode) {
    var leftParent = predecessorsOf(leftNode).first;
    return successorsOf(leftParent).contains(rightNode);
  }

  bool isLeaf(TreeGraph graph, TreeNode node) {
    return successorsOf(node).isEmpty;
  }

  TreeNode? getLeftSibling(TreeGraph graph, TreeNode node) {
    if (!hasLeftSibling(graph, node)) {
      return null;
    } else {
      var parent = predecessorsOf(node).first;
      var children = successorsOf(parent);
      var nodeIndex = children.indexOf(node);
      return children[nodeIndex - 1];
    }
  }

  bool hasLeftSibling(TreeGraph graph, TreeNode node) {
    var parents = predecessorsOf(node);
    if (parents.isEmpty) {
      return false;
    } else {
      var parent = parents.first;
      var nodeIndex = successorsOf(parent).indexOf(node);
      return nodeIndex > 0;
    }
  }

  TreeNode? getRightSibling(TreeGraph graph, TreeNode node) {
    if (!hasRightSibling(graph, node)) {
      return null;
    } else {
      var parent = predecessorsOf(node).first;
      var children = successorsOf(parent);
      var nodeIndex = children.indexOf(node);
      return children[nodeIndex + 1];
    }
  }

  bool hasRightSibling(TreeGraph graph, TreeNode node) {
    var parents = predecessorsOf(node);
    if (parents.isEmpty) {
      return false;
    } else {
      var parent = parents[0];
      List children = successorsOf(parent);
      var nodeIndex = children.indexOf(node);
      return nodeIndex < children.length - 1;
    }
  }

  TreeNode getLeftMostChild(TreeGraph graph, TreeNode? node) {
    return successorsOf(node).first;
  }

  TreeNode? getRightMostChild(TreeGraph graph, TreeNode? node) {
    var children = successorsOf(node);
    return children.isEmpty ? null : children.last;
  }

  void positionNodes(TreeGraph graph) {
    var doesNeedReverseOrder = needReverseOrder();

    var offset = getOffset(graph, doesNeedReverseOrder);
    var nodes = sortByLevel(graph, doesNeedReverseOrder);
    var firstLevel = getNodeData(nodes.first)?.depth ?? 0;
    var localMaxSize = findMaxSize(filterByLevel(nodes, firstLevel));
    var currentLevel = doesNeedReverseOrder ? firstLevel : 0;

    var globalPadding = 0.0;
    var localPadding = 0.0;
    nodes.forEach((node) {
      final depth = getNodeData(node)?.depth ?? 0;
      if (depth != currentLevel) {
        if (doesNeedReverseOrder) {
          globalPadding -= localPadding;
        } else {
          globalPadding += localPadding;
        }
        localPadding = 0.0;
        currentLevel = depth;

        localMaxSize = findMaxSize(filterByLevel(nodes, currentLevel));
      }

      final height = node.height;
      final width = node.width;
      switch (configuration.orientation) {
        case TreeLayoutOrientation.topBottom:
          if (height > minNodeHeight) {
            final diff = height - minNodeHeight;
            localPadding = max(localPadding, diff);
          }
          break;
        case TreeLayoutOrientation.bottomTop:
          if (height < localMaxSize.height) {
            var diff = localMaxSize.height - height;
            node.position -= Offset(0, diff);
            localPadding = max(localPadding, diff);
          }
          break;
        case TreeLayoutOrientation.leftRight:
          if (width > minNodeWidth) {
            final diff = width - minNodeWidth;
            localPadding = max(localPadding, diff);
          }
          break;
        case TreeLayoutOrientation.rightLeft:
          if (width < localMaxSize.width) {
            var diff = localMaxSize.width - width;
            node.position -= Offset(0, diff);
            localPadding = max(localPadding, diff);
          }
          break;
        default:
          break;
      }

      node.position = getPosition(node, globalPadding, offset);
    });
  }

  void shiftCoordinates(TreeGraph graph, double shiftX, double shiftY) {
    graph.nodes.forEach((node) {
      node.position = (Offset(node.x + shiftX, node.y + shiftY));
    });
  }

  Size findMaxSize(List<TreeNode> nodes) {
    var width = double.negativeInfinity;
    var height = double.negativeInfinity;

    nodes.forEach((node) {
      width = max(width, node.width);
      height = max(height, node.height);
    });

    return Size(width, height);
  }

  Offset getOffset(TreeGraph graph, bool needReverseOrder) {
    var offsetX = double.infinity;
    var offsetY = double.infinity;

    if (needReverseOrder) {
      offsetY = double.minPositive;
    }

    graph.nodes.forEach((node) {
      if (needReverseOrder) {
        offsetX = min(offsetX, node.x);
        offsetY = max(offsetY, node.y);
      } else {
        offsetX = min(offsetX, node.x);
        offsetY = min(offsetY, node.y);
      }
    });

    return Offset(offsetX, offsetY);
  }

  Offset getPosition(TreeNode node, double globalPadding, Offset offset) {
    if (configuration.orientation == TreeLayoutOrientation.fourWay) {
      // Tương tự như CENTER_VERTICAL và CENTER_OUTWARD
      return Offset(
          node.x + (offset.dx.isFinite ? -offset.dx : 0) + globalPadding,
          node.y + (offset.dy.isFinite ? -offset.dy : 0) + globalPadding);
    } else if (isCenterOutward()) {
      // For center outward layout, we keep the positioning from secondWalk
      // but adjust to center the graph in the available space
      return Offset(
          node.x + (offset.dx.isFinite ? -offset.dx : 0) + globalPadding,
          node.y + (offset.dy.isFinite ? -offset.dy : 0) + globalPadding);
    }

    Offset finalOffset;
    switch (configuration.orientation) {
      case TreeLayoutOrientation.topBottom:
        finalOffset = Offset(node.x - offset.dx, node.y + globalPadding);
        break;
      case TreeLayoutOrientation.bottomTop:
        finalOffset =
            Offset(node.x - offset.dx, offset.dy - node.y - globalPadding);
        break;
      case TreeLayoutOrientation.leftRight:
        finalOffset = Offset(node.y + globalPadding, node.x - offset.dx);
        break;
      case TreeLayoutOrientation.rightLeft:
        finalOffset =
            Offset(offset.dy - node.y - globalPadding, node.x - offset.dx);
        break;
      default:
        finalOffset = Offset(0, 0);
        break;
    }

    return finalOffset;
  }

  List<TreeNode> sortByLevel(TreeGraph graph, bool descending) {
    var nodes = <TreeNode>[...graph.nodes];
    if (descending) {
      nodes = nodes.reversed.toList();
    }
    nodes.sort((data1, data2) => compare(
        getNodeData(data1)?.depth ?? 0, getNodeData(data2)?.depth ?? 0));

    return nodes;
  }

  List<TreeNode> filterByLevel(List<TreeNode> nodes, int? level) {
    return nodes.where((node) => getNodeData(node)?.depth == level).toList();
  }

  void initData(TreeGraph? graph) {
    graph?.nodes.forEach((node) {
      var nodeDatab = BuchheimWalkerNodeData();
      nodeDatab.ancestor = node;

      nodeData[node] = nodeDatab;
    });

    graph?.edges.forEach((element) {
      nodeData[element.source]?.successorNodes.add(element.destination);
      nodeData[element.destination]?.predecessorNodes.add(element.source);
    });
  }

  BuchheimWalkerNodeData? getNodeData(TreeNode? node) {
    return node == null ? null : nodeData[node];
  }

  bool hasSuccessor(TreeNode? node) => successorsOf(node).isNotEmpty;

  bool hasPredecessor(TreeNode node) => predecessorsOf(node).isNotEmpty;

  List<TreeNode> successorsOf(TreeNode? node) {
    return nodeData[node]?.successorNodes ?? [];
  }

  List<TreeNode> predecessorsOf(TreeNode? node) {
    return nodeData[node]?.predecessorNodes ?? [];
  }

  TreeLayoutAlgorithm(this.configuration);

  @override
  void setFocusedNode(TreeNode node) {}

  @override
  void init(TreeGraph? graph) {
    var firstNode = getFirstNode(graph!);
    firstWalk(graph, firstNode, 0, 0);
    secondWalk(graph, firstNode, 0.0);
    checkUnconnectedNotes(graph);
    positionNodes(graph);
    // shiftCoordinates(graph, shiftX, shiftY);
  }

  @override
  void step(TreeGraph? graph) {
    var firstNode = getFirstNode(graph!);
    firstWalk(graph, firstNode, 0, 0);
    secondWalk(graph, firstNode, 0.0);
    checkUnconnectedNotes(graph);
    positionNodes(graph);
  }

  @override
  void setDimensions(double width, double height) {
    // graphWidth = width;
    // graphHeight = height;
  }

  /// Full-graph AABB collision resolution across all nodes (regardless of depth)
  /// so no two nodes' bounding boxes overlap.
  void resolveCollisions(TreeGraph graph) {
    const double minPadding = 16.0;
    const int maxIterations = 50;
    final nodes = graph.nodes;
    if (nodes.length < 2) return;

    for (int iteration = 0; iteration < maxIterations; iteration++) {
      bool hasCollision = false;

      for (int i = 0; i < nodes.length; i++) {
        for (int j = i + 1; j < nodes.length; j++) {
          final nodeA = nodes[i];
          final nodeB = nodes[j];

          final centerAx = nodeA.x + nodeA.width / 2;
          final centerAy = nodeA.y + nodeA.height / 2;
          final centerBx = nodeB.x + nodeB.width / 2;
          final centerBy = nodeB.y + nodeB.height / 2;

          final requiredX = (nodeA.width + nodeB.width) / 2 + minPadding;
          final requiredY = (nodeA.height + nodeB.height) / 2 + minPadding;

          final dx = centerBx - centerAx;
          final dy = centerBy - centerAy;
          final actualX = dx.abs();
          final actualY = dy.abs();

          if (actualX < requiredX && actualY < requiredY) {
            hasCollision = true;

            final overlapX = requiredX - actualX;
            final overlapY = requiredY - actualY;

            final isARoot = (getNodeData(nodeA)?.depth ?? 0) == 0;
            final isBRoot = (getNodeData(nodeB)?.depth ?? 0) == 0;

            Offset deltaA = Offset.zero;
            Offset deltaB = Offset.zero;

            if (overlapX <= overlapY) {
              final dir = dx >= 0 ? 1.0 : -1.0;
              final shift = overlapX + 1.0;
              if (isARoot) {
                deltaB = Offset(dir * shift, 0);
              } else if (isBRoot) {
                deltaA = Offset(-dir * shift, 0);
              } else {
                deltaA = Offset(-dir * shift / 2, 0);
                deltaB = Offset(dir * shift / 2, 0);
              }
            } else {
              final dir = dy >= 0 ? 1.0 : -1.0;
              final shift = overlapY + 1.0;
              if (isARoot) {
                deltaB = Offset(0, dir * shift);
              } else if (isBRoot) {
                deltaA = Offset(0, -dir * shift);
              } else {
                deltaA = Offset(0, -dir * shift / 2);
                deltaB = Offset(0, dir * shift / 2);
              }
            }

            if (deltaA != Offset.zero) {
              nodeA.position = Offset(nodeA.x + deltaA.dx, nodeA.y + deltaA.dy);
            }
            if (deltaB != Offset.zero) {
              nodeB.position = Offset(nodeB.x + deltaB.dx, nodeB.y + deltaB.dy);
            }
          }
        }
      }

      if (!hasCollision) break;
    }
  }

  double _calculateSectorAngle(TreeGraph graph, TreeNode node) {
    // Lấy độ sâu của node từ nodeData
    final int depth = getNodeData(node)!.depth;

    if (depth == 0) {
      // Root node có phạm vi 360 độ
      return 2 * pi;
    }

    TreeNode parent = graph.predecessorsOf(node).first;
    List<TreeNode> siblings = graph.successorsOf(parent);
    int totalSiblings = siblings.length;

    if (depth == 1) {
      // Node level 1 có phạm vi góc bằng nhau
      return 2 * pi / totalSiblings;
    } else {
      // Tính góc sector dựa trên góc của parent và số lượng siblings
      double parentSectorAngle = _calculateSectorAngle(graph, parent);
      return parentSectorAngle / max(1, totalSiblings);
    }
  }

  void resolveRadialCollisions(TreeGraph graph) {
    // Nhóm các node theo cấp độ
    final nodesByLevel = <int, List<TreeNode>>{};
    for (var node in graph.nodes) {
      final depth = getNodeData(node)!.depth;
      nodesByLevel.putIfAbsent(depth, () => []).add(node);
    }

    // Xử lý từng cấp, bắt đầu từ cấp 2 trở lên
    for (int level = 2; level <= nodesByLevel.keys.fold(0, max); level++) {
      if (!nodesByLevel.containsKey(level)) continue;

      var nodesAtLevel = nodesByLevel[level]!;

      // Nhóm các node theo node cha
      Map<TreeNode, List<TreeNode>> nodesByParent = {};
      for (var node in nodesAtLevel) {
        final parent = graph.predecessorsOf(node).first;
        nodesByParent.putIfAbsent(parent, () => []).add(node);
      }

      // Xử lý va chạm trong mỗi nhóm con
      nodesByParent.forEach((parent, children) {
        // Sắp xếp các node con theo góc
        children.sort((a, b) {
          final angleA = atan2(a.y - parent.y, a.x - parent.x);
          final angleB = atan2(b.y - parent.y, b.x - parent.x);
          return angleA.compareTo(angleB);
        });

        // Điều chỉnh bán kính để tránh va chạm
        for (int i = 0; i < children.length; i++) {
          for (int j = i + 1; j < children.length; j++) {
            final nodeA = children[i];
            final nodeB = children[j];

            // Tính khoảng cách giữa hai node
            final dx = nodeB.x - nodeA.x;
            final dy = nodeB.y - nodeA.y;
            final distance = sqrt(dx * dx + dy * dy);

            // Khoảng cách tối thiểu cần thiết
            final minDistance = (nodeA.width + nodeB.width) / 2 + 10;

            if (distance < minDistance) {
              // Tăng bán kính của node thứ hai
              final directionX = dx / distance;
              final directionY = dy / distance;
              final adjustment = (minDistance - distance) * 1.2;

              // Di chuyển node thứ hai ra xa thêm
              nodeB.position = Offset(nodeB.x + directionX * adjustment,
                  nodeB.y + directionY * adjustment);
            }
          }
        }
      });
    }
  }
}
