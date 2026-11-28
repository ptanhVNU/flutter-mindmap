import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:flutter_mind_map/src/ui/background.dart';
import 'package:flutter_mind_map/src/ui/draw_arrow.dart';
import 'package:flutter_mind_map/src/ui/element_widget.dart';

/// Main flow chart Widget.
/// It displays the background grid, all the elements and connection lines
class MindMap extends StatefulWidget {
  ///
  const MindMap({
    required this.controller,
    super.key,
    this.onElementPressed,
    this.onElementSecondaryTapped,
    this.onElementLongPressed,
    this.onElementSecondaryLongTapped,
    this.onDashboardTapped,
    this.onDashboardSecondaryTapped,
    this.onDashboardLongTapped,
    this.onDashboardSecondaryLongTapped,
    this.onScaleUpdate,
    this.onNewConnection,
  });

  /// callback for tap on dashboard
  final void Function(BuildContext context, Offset position)? onDashboardTapped;

  /// callback for long tap on dashboard
  final void Function(BuildContext context, Offset position)?
      onDashboardLongTapped;

  /// callback for mouse right click on dashboard
  final void Function(BuildContext context, Offset postision)?
      onDashboardSecondaryTapped;

  /// callback for mouse right click long press on dashboard
  final void Function(BuildContext context, Offset position)?
      onDashboardSecondaryLongTapped;

  /// callback for element pressed
  final void Function(
    BuildContext context,
    Offset position,
    NodeElement element,
  )? onElementPressed;

  /// callback for mouse right click event on an element
  final void Function(
    BuildContext context,
    Offset position,
    NodeElement element,
  )? onElementSecondaryTapped;

  /// callback for element long pressed
  final void Function(
    BuildContext context,
    Offset position,
    NodeElement element,
  )? onElementLongPressed;

  /// callback for right click long press event on an element
  final void Function(
    BuildContext context,
    Offset position,
    NodeElement element,
  )? onElementSecondaryLongTapped;

  /// callback when adding a new connection
  final ConnectionListener? onNewConnection;

  /// The controller that manages the elements and their connections
  final MindMapController controller;

  /// Trigger for the scale change
  final void Function(double scale)? onScaleUpdate;

  @override
  State<MindMap> createState() => _MindMapState();
}

class _MindMapState extends State<MindMap> with TickerProviderStateMixin {
  /// Animation controller for mind map navigation and transformations
  late MindMapAnimationController _animationController;

  /// Allows or disables node dragging
  /// Used when there is more than 1 touch point (multi-touch)
  final isDragEnabled = ValueNotifier<bool>(true);

  /// Size of the mind map widget, updated from LayoutBuilder
  late Size size;

  /// Key to access grid background in the widget tree
  final gridKey = GlobalKey();

  /// Initial tap position when user taps down (primary touch)
  var tapDownPos = Offset.zero;

  /// Initial tap position when user taps down with right mouse button or secondary touch
  var secondaryTapDownPos = Offset.zero;

  /// Current number of touch points on the screen (used to determine multi-touch)
  int _pointCount = 0;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = MindMapAnimationController(
      mindMapController: widget.controller,
      vsync: this,
    );

    widget.controller.addListener(_elementChanged);

    if (widget.onScaleUpdate != null) {
      widget.controller.backgroundParams.addOnScaleUpdateListener(
        widget.onScaleUpdate!,
      );
    }
    if (widget.onNewConnection != null) {
      widget.controller.addConnectionListener(widget.onNewConnection!);
    }

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      _animationController.setSize(size);
      _animationController.initialize();
    });
  }

  void _elementChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    /// get dashboard position after first frame is drawn
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (mounted) {
        final object = context.findRenderObject() as RenderBox?;
        if (object != null) {
          final translation = object.getTransformTo(null).getTranslation();
          final size = object.semanticBounds.size;
          final position = Offset(translation.x, translation.y);

          widget.controller.setDashboardSize(size);
          widget.controller.setDashboardPosition(position);
        }
      }
    });

    // disabling default browser context menu on web
    if (kIsWeb) BrowserContextMenu.disableContextMenu();

    return SizedBox.expand(
      child: Listener(
        onPointerDown: (event) {
          _pointCount++;
          if (_pointCount > 1) {
            isDragEnabled.value = false;
          }
        },
        onPointerUp: (event) {
          _pointCount--;
          if (_pointCount <= 1) {
            isDragEnabled.value = true;
          }
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: MindMapBackground(
                params: widget.controller.backgroundParams,
                transformationListenable:
                    _animationController.transformationController,
              ),
            ),
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  size = constraints.biggest;
                  _animationController.setSize(size);
                  return InteractiveViewer(
                    transformationController:
                        _animationController.transformationController,
                    minScale: widget.controller.minimumZoomFactor,
                    maxScale: widget.controller.maximumZoomFactor,
                    scaleEnabled: true,
                    panEnabled: true,
                    boundaryMargin: const EdgeInsets.all(double.infinity),
                    onInteractionStart: _animationController.onInteractionStart,
                    onInteractionUpdate:
                        _animationController.onInteractionUpdate,
                    onInteractionEnd: _animationController.onInteractionEnd,
                    child: SizedBox(
                      width: size.width,
                      height: size.height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Dashboard tap / secondary tap hit target
                          Positioned.fill(
                            child: GestureDetector(
                              key: gridKey,
                              behavior: HitTestBehavior.translucent,
                              onTapDown: (details) {
                                tapDownPos = details.localPosition;
                              },
                              onSecondaryTapDown: (details) {
                                secondaryTapDownPos = details.localPosition;
                              },
                              onTap: widget.onDashboardTapped == null
                                  ? null
                                  : () => widget.onDashboardTapped!(
                                        gridKey.currentContext ?? context,
                                        tapDownPos,
                                      ),
                              onLongPress: widget.onDashboardLongTapped == null
                                  ? null
                                  : () => widget.onDashboardLongTapped!(
                                        gridKey.currentContext ?? context,
                                        tapDownPos,
                                      ),
                              onSecondaryTap: () {
                                widget.onDashboardSecondaryTapped?.call(
                                  gridKey.currentContext ?? context,
                                  secondaryTapDownPos,
                                );
                              },
                              onSecondaryLongPress: () {
                                widget.onDashboardSecondaryLongTapped?.call(
                                  gridKey.currentContext ?? context,
                                  secondaryTapDownPos,
                                );
                              },
                              child: const SizedBox.expand(),
                            ),
                          ),

                          // Draw all connections in a single batched canvas pass
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ConnectionsLayer(
                                controller: widget.controller,
                              ),
                            ),
                          ),

                          // Draw elements with stable keys and isolated repaint boundaries
                          for (int i = 0;
                              i < widget.controller.elements.length;
                              i++)
                            RepaintBoundary(
                              key: ValueKey(widget.controller.elements[i].id),
                              child: ValueListenableBuilder<bool>(
                                valueListenable: isDragEnabled,
                                builder: (context, value, child) {
                                  final currentElement =
                                      widget.controller.elements[i];
                                  return ElementWidget(
                                    dashboard: widget.controller,
                                    element: currentElement,
                                    canDrag: value,
                                    onElementPressed:
                                        widget.onElementPressed == null
                                            ? null
                                            : (context, position) {
                                                widget.onElementPressed!(
                                                  context,
                                                  currentElement.position,
                                                  currentElement,
                                                );

                                                _animationController
                                                    .animateToElement(
                                                  currentElement,
                                                  scale: 1.0,
                                                );
                                              },
                                    onElementSecondaryTapped:
                                        widget.onElementSecondaryTapped == null
                                            ? null
                                            : (context, position) => widget
                                                    .onElementSecondaryTapped!(
                                                  context,
                                                  position,
                                                  currentElement,
                                                ),
                                    onElementLongPressed:
                                        widget.onElementLongPressed == null
                                            ? null
                                            : (context, position) =>
                                                widget.onElementLongPressed!(
                                                  context,
                                                  position,
                                                  currentElement,
                                                ),
                                    onElementSecondaryLongTapped: widget
                                                .onElementSecondaryLongTapped ==
                                            null
                                        ? null
                                        : (context, position) => widget
                                                .onElementSecondaryLongTapped!(
                                              context,
                                              position,
                                              currentElement,
                                            ),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      _animationController.setZoom(
                        1.2 * widget.controller.zoomFactor,
                      );
                    },
                    icon: const Icon(Icons.zoom_in),
                  ),
                  IconButton(
                    onPressed: () {
                      _animationController.setZoom(
                        widget.controller.zoomFactor / 1.2,
                      );
                    },
                    icon: const Icon(Icons.zoom_out),
                  ),
                  IconButton(
                    onPressed: () {
                      if (widget.controller.elements.isEmpty) return;
                      final root = widget.controller.elements.firstWhere(
                        (e) => e.isRoot,
                        orElse: () => widget.controller.elements.first,
                      );
                      _animationController.animateToElement(
                        root,
                        scale: 1,
                      );
                    },
                    icon: const Icon(Icons.center_focus_strong),
                  ),
                  IconButton(
                    onPressed: () {
                      widget.controller
                          .updateTheme(!widget.controller.isDarkMode);
                    },
                    icon: const Icon(Icons.dark_mode),
                  ),
                  IconButton(
                    onPressed: () {
                      _animationController.moveToNextElement();
                    },
                    icon: const Icon(Icons.arrow_right),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_elementChanged);
    if (widget.onScaleUpdate != null) {
      widget.controller.backgroundParams.removeOnScaleUpdateListener(
        widget.onScaleUpdate!,
      );
    }
    _animationController.dispose();
    isDragEnabled.dispose();
    super.dispose();
  }
}
