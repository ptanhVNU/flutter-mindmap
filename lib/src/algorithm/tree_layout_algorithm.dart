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
    firstWalk(graph, firstNode, 0, 0);
    secondWalk(graph, firstNode, 0.0);
    checkUnconnectedNotes(graph);
    positionNodes(graph);

    resolveCollisions(graph);

    shiftCoordinates(graph, shiftX, shiftY);
    return calculateGraphSize(graph);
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
      nodes.reversed;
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

  // Thêm hàm này vào class TreeLayoutAlgorithm
  void resolveCollisions(TreeGraph graph) {
    const double minDistance = 10.0; // Khoảng cách tối thiểu giữa các node
    const int maxIterations = 5;

    for (int iteration = 0; iteration < maxIterations; iteration++) {
      bool hasCollision = false;

      // Nhóm các node theo cấp độ để chỉ so sánh nodes ở cùng cấp
      final nodesByLevel = <int, List<TreeNode>>{};
      for (var node in graph.nodes) {
        final depth = getNodeData(node)?.depth ?? 0;
        nodesByLevel.putIfAbsent(depth, () => []).add(node);
      }

      // Kiểm tra và giải quyết va chạm theo từng cấp
      nodesByLevel.forEach((level, nodes) {
        for (int i = 0; i < nodes.length; i++) {
          for (int j = i + 1; j < nodes.length; j++) {
            final nodeA = nodes[i];
            final nodeB = nodes[j];

            // Tính khoảng cách tối thiểu cần thiết giữa hai node
            final requiredDistanceX =
                (nodeA.width + nodeB.width) / 2 + minDistance;
            final requiredDistanceY =
                (nodeA.height + nodeB.height) / 2 + minDistance;

            // Tính khoảng cách thực tế
            final actualDistanceX = (nodeA.x - nodeB.x).abs();
            final actualDistanceY = (nodeA.y - nodeB.y).abs();

            // Kiểm tra va chạm
            if (actualDistanceX < requiredDistanceX &&
                actualDistanceY < requiredDistanceY) {
              hasCollision = true;

              // Tính vector di chuyển để tách hai node
              final overlapX = requiredDistanceX - actualDistanceX;
              final overlapY = requiredDistanceY - actualDistanceY;

              if (overlapX <= overlapY) {
                // Di chuyển theo trục X
                final direction = nodeA.x < nodeB.x ? -1.0 : 1.0;
                nodeA.position =
                    Offset(nodeA.x + direction * overlapX / 2, nodeA.y);
                nodeB.position =
                    Offset(nodeB.x - direction * overlapX / 2, nodeB.y);
              } else {
                // Di chuyển theo trục Y
                final direction = nodeA.y < nodeB.y ? -1.0 : 1.0;
                nodeA.position =
                    Offset(nodeA.x, nodeA.y + direction * overlapY / 2);
                nodeB.position =
                    Offset(nodeB.x, nodeB.y - direction * overlapY / 2);
              }
            }
          }
        }
      });

      // Nếu không còn va chạm, dừng lại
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
