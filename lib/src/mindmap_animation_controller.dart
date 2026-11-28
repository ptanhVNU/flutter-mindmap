import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

/// Controller to manage mind map animations and navigation
class MindMapAnimationController extends ChangeNotifier {
  MindMapAnimationController({
    required this.mindMapController,
    required TickerProvider vsync,
  }) : _animationController = AnimationController(vsync: vsync) {
    _animationController.addListener(_animationTick);
  }

  /// Reference to the main mind map controller
  final MindMapController mindMapController;

  /// Controls the animation when moving between nodes
  late final AnimationController _animationController;

  /// Controls the transformations (scale, translate) of the InteractiveViewer
  final transformationController = TransformationController();

  /// The center point of the viewport when starting the animation
  Offset? _startViewportCenter;

  /// Initial zoom factor when starting the animation
  double _startScale = 1.0;

  /// Target zoom factor when ending the animation
  double _targetScale = 1.0;

  /// Start position in scene space when beginning the animation
  Offset? _startPosition;

  /// Target position in scene space when ending the animation
  Offset? _targetPosition;

  /// Easing curve applied to the animation
  /// easeOutQuint makes the animation slow down as it approaches the target
  Curve _curve = Curves.easeOutQuint;

  /// Stores the scale factor from the previous scale operation for delta calculation
  double _oldScaleUpdateDelta = 0;

  /// Zoom factor when zooming in to view node details (1.2 = zoom in 20%)
  double _zoomInScale = 1.2;

  /// Initial scale factor when initializing the mind map
  final double initialScale = 1.0;

  /// Current size of the mind map widget
  Size? _size;

  /// Navigation state management
  NavigationState _navState = NavigationState.root;
  int _currentLevel1Index = -1;
  List<NodeElement> _level1Nodes = [];
  NodeElement? _rootNode;

  /// Getters
  AnimationController get animationController => _animationController;
  double get oldScaleUpdateDelta => _oldScaleUpdateDelta;
  Size? get size => _size;

  /// Set the size of the mind map widget
  void setSize(Size size) {
    _size = size;
  }

  /// Initialize the mind map view
  void initialize() {
    if (_size == null) return;

    final center = _size!.center(Offset.zero);
    Offset targetSceneCenter = Offset.zero;
    if (mindMapController.elements.isNotEmpty) {
      final root = mindMapController.elements.firstWhere(
        (e) => e.isRoot,
        orElse: () => mindMapController.elements.first,
      );
      targetSceneCenter = Offset(
        root.position.dx + (root.size.width + root.iconSize) / 2,
        root.position.dy + (root.size.height + root.iconSize) / 2,
      );
    }

    transformationController.value = composeMatrixFromOffsets(
      scale: initialScale,
      translate: center - targetSceneCenter * initialScale,
      anchor: Offset.zero,
    );
    mindMapController.backgroundParams.scale = initialScale;
  }

  /// Zoom smoothly around [focalPoint] (defaults to viewport center).
  void setZoom(double factor, {Offset? focalPoint}) {
    if (_size == null) return;
    final clampedFactor = factor.clamp(
      mindMapController.minimumZoomFactor,
      mindMapController.maximumZoomFactor,
    );
    final currentMatrix = transformationController.value;
    final currentScale = currentMatrix.getMaxScaleOnAxis();
    if ((clampedFactor - currentScale).abs() < 1e-6) return;

    final focal = focalPoint ?? _size!.center(Offset.zero);
    final sceneFocal = transformationController.toScene(focal);
    final newTranslate = focal - sceneFocal * clampedFactor;

    transformationController.value = composeMatrixFromOffsets(
      scale: clampedFactor,
      translate: newTranslate,
      anchor: Offset.zero,
    );
    mindMapController.backgroundParams.scale = clampedFactor;
  }

  /// Handle animation tick
  void _animationTick() {
    if (_startViewportCenter == null ||
        _startPosition == null ||
        _targetPosition == null ||
        _size == null) return;

    final progress = _curve.transform(_animationController.value);
    final currentScale = ui.lerpDouble(_startScale, _targetScale, progress)!;

    final currentPosition = Offset(
      ui.lerpDouble(_startPosition!.dx, _targetPosition!.dx, progress)!,
      ui.lerpDouble(_startPosition!.dy, _targetPosition!.dy, progress)!,
    );

    final center = _size!.center(Offset.zero);
    final adjustedPosition = Offset(
      center.dx - (currentPosition.dx * currentScale),
      center.dy - (currentPosition.dy * currentScale),
    );

    transformationController.value = composeMatrixFromOffsets(
      scale: currentScale,
      translate: adjustedPosition,
      anchor: Offset.zero,
    );
    mindMapController.backgroundParams.scale = currentScale;

    if (_animationController.value == 1.0) {
      _startPosition = null;
      _targetPosition = null;
    }
  }

  /// Move sequentially through the nodes in the mind map in a structured order.
  ///
  /// Flow:
  /// 1. Root node: Start from the root node
  /// 2. Level 1 node: Move to level 1 node (direct child of root)
  /// 3. View child nodes:
  ///    - If level 1 node has children: Calculate offset based on relative position to root
  ///      + If node is left of root: Move view to the right so child nodes appear on the left
  ///      + If node is right of root: Move view to the left so child nodes appear on the right
  ///      + Similarly for top/bottom
  ///    - If node has no children: Skip this step, continue to next level 1 node
  /// 4. Return to step 2 with the next level 1 node until all are traversed
  /// 5. When all level 1 nodes are traversed, return to root node and start over
  ///
  /// States:
  /// - NavigationState.root: Viewing root node
  /// - NavigationState.level1: Viewing level 1 node
  /// - NavigationState.viewChildren: Viewing level 1 node and its child nodes
  void moveToNextElement() {
    // Initialize data if first run
    if (_rootNode == null) {
      // Find root node
      _rootNode = mindMapController.elements.firstWhere(
        (element) => element.isRoot,
        orElse: () => mindMapController.elements.first,
      );

      // Get list of level 1 nodes
      _level1Nodes = mindMapController.elements
          .where((element) => element.data.parentId == _rootNode!.id)
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      _navState = NavigationState.root;
    }

    switch (_navState) {
      case NavigationState.root:
        // Move to root node
        animateToElement(
          _rootNode!,
          scale: _zoomInScale,
        );

        // Switch to traversing level 1 nodes
        _navState = NavigationState.level1;
        _currentLevel1Index = 0;
        break;

      case NavigationState.level1:
        // Check if all level 1 nodes have been traversed
        if (_currentLevel1Index >= _level1Nodes.length) {
          // Reset to root node and start over
          _navState = NavigationState.root;
          _currentLevel1Index = -1;
          moveToNextElement();
          return;
        }

        // Get current level 1 node
        final currentNode = _level1Nodes[_currentLevel1Index];

        // First, always move to the level 1 node
        animateToElement(
          currentNode,
          scale: _zoomInScale,
        );

        // Find child nodes to check
        final childNodes = mindMapController.elements.where((element) {
          if (element.isRoot || element.next.isEmpty) return false;
          return element.next.first.destElementId == currentNode.id;
        }).toList();

        // If there are child nodes, switch to viewing child nodes state
        // If no child nodes, move to the next level 1 node
        if (childNodes.isNotEmpty) {
          _navState = NavigationState.viewChildren;
        } else {
          _currentLevel1Index++; // Move to next node
        }
        break;

      case NavigationState.viewChildren:
        // Get current level 1 node
        final currentNode = _level1Nodes[_currentLevel1Index];

        // Determine the position of the node relative to root
        final isLeftOfRoot = currentNode.position.dx < _rootNode!.position.dx;
        final distanceX =
            (currentNode.position.dx - _rootNode!.position.dx).abs();

        final isAboveRoot = currentNode.position.dy < _rootNode!.position.dy;
        final distanceY =
            (currentNode.position.dy - _rootNode!.position.dy).abs();

        // Calculate offset based on relative position
        double offsetX = 0;
        double offsetY = 0;

        final orientation = mindMapController.config.orientation;

        if (isLeftOfRoot) {
          // If node is left of root, move view so node is offset to the right
          offsetX = -(distanceX + currentNode.size.width / 3);
        } else {
          // If node is right of root, move view so node is offset to the left
          offsetX = distanceX + currentNode.size.width / 3;
        }

        if (orientation == TreeLayoutOrientation.topBottom ||
            orientation == TreeLayoutOrientation.bottomTop) {
          offsetX = 0;
        }

        if (isAboveRoot) {
          // If node is above root, move view so node is offset downward
          offsetY = -(distanceY + currentNode.size.height / 3);
        } else {
          // If node is below root, move view so node is offset upward
          offsetY = distanceY + currentNode.size.height / 3;
        }

        if (orientation == TreeLayoutOrientation.leftRight ||
            orientation == TreeLayoutOrientation.rightLeft) {
          offsetY = 0;
        }

        // Calculate new position
        final centerX =
            currentNode.position.dx + currentNode.size.width / 2 + offsetX;
        final centerY =
            currentNode.position.dy + currentNode.size.height / 2 + offsetY;

        // Animate to adjusted position to see child nodes
        animateToPosition(
          dx: centerX,
          dy: centerY,
          scale: 0.75,
        );

        // Move to next level 1 node
        _currentLevel1Index++;
        _navState = NavigationState.level1;
        break;
    }
  }

  /// Animate to a specific element
  void animateToElement(
    NodeElement element, {
    double scale = 1.0,
  }) {
    animateToPosition(
      dx: element.position.dx + element.size.width / 2,
      dy: element.position.dy + element.size.height / 2,
      scale: scale,
    );
  }

  /// Animate to a specific position
  void animateToPosition({
    double dx = 0,
    double dy = 0,
    double scale = 1.0,
  }) {
    if (_size == null) return;

    if (_animationController.isAnimating) {
      _animationController.stop();
    }

    _targetScale = scale;

    // Store the current viewport position
    _startViewportCenter = Offset(
      _size!.width / 2,
      _size!.height / 2,
    );

    // Get current position in scene space
    final center = _size!.center(Offset.zero);
    final currentViewportCenter = transformationController.toScene(center);
    _startPosition = Offset(currentViewportCenter.dx, currentViewportCenter.dy);

    // Calculate target position as the center of the element
    _targetPosition = Offset(dx, dy);

    _startScale = transformationController.value.getMaxScaleOnAxis();

    // Configure animation
    _animationController.duration = const Duration(milliseconds: 500);
    _animationController.forward(from: 0);
  }

  /// Stop a running animation
  void stopAnimation() {
    _animationController.stop();
    _animationController.reset();
  }

  /// Handle interaction start
  void onInteractionStart(ScaleStartDetails details) {
    if (_animationController.status == AnimationStatus.forward) {
      stopAnimation();
    }
  }

  /// Handle interaction end
  void onInteractionEnd(ScaleEndDetails details) {
    mindMapController.backgroundParams.scale =
        transformationController.value.getMaxScaleOnAxis();
  }

  /// Handle interaction update
  void onInteractionUpdate(ScaleUpdateDetails details) {
    mindMapController.backgroundParams.scale =
        transformationController.value.getMaxScaleOnAxis();
  }

  @override
  void dispose() {
    _animationController.removeListener(_animationTick);
    _animationController.dispose();
    transformationController.dispose();
    super.dispose();
  }
}

/// Compose a transformation matrix from offsets
Matrix4 composeMatrixFromOffsets({
  double scale = 1.0,
  double rotation = 0,
  Offset translate = Offset.zero,
  Offset anchor = Offset.zero,
}) {
  final double c = math.cos(rotation) * scale;
  final double s = math.sin(rotation) * scale;
  final double dx = translate.dx - c * anchor.dx + s * anchor.dy;
  final double dy = translate.dy - s * anchor.dx - c * anchor.dy;
  return Matrix4(c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, dx, dy, 0, 1);
}

/// Navigation states for traversing the mind map
enum NavigationState {
  root, // Viewing root node
  level1, // Viewing level 1 node
  viewChildren, // Viewing child nodes of current level 1 node
}
