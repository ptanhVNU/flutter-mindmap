import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

import 'package:flutter_mind_map/src/objects/rectangle_widget.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

/// Widget that use [element] properties to display it on the dashboard scene
class ElementWidget extends StatefulWidget {
  ///
  const ElementWidget({
    required this.dashboard,
    required this.element,
    this.canDrag = true,
    this.onElementPressed,
    this.onElementSecondaryTapped,
    this.onElementLongPressed,
    this.onElementSecondaryLongTapped,
    super.key,
  });

  ///
  final MindMapController dashboard;

  ///
  final NodeElement element;

  ///
  final void Function(BuildContext context, Offset position)? onElementPressed;

  ///
  final void Function(BuildContext context, Offset position)?
      onElementSecondaryTapped;

  ///
  final void Function(BuildContext context, Offset position)?
      onElementLongPressed;

  ///
  final void Function(BuildContext context, Offset position)?
      onElementSecondaryLongTapped;

  final bool canDrag;

  @override
  State<ElementWidget> createState() => _ElementWidgetState();
}

class _ElementWidgetState extends State<ElementWidget> {
  // local widget touch position when start dragging
  Offset delta = Offset.zero;

  @override
  void initState() {
    super.initState();

    widget.element.addListener(_elementChanged);
  }

  @override
  void dispose() {
    widget.element.removeListener(_elementChanged);
    super.dispose();
  }

  void _elementChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // get type of element widget for each element: children, parent, sibling
    Widget element = RectangleWidget(element: widget.element);

    element = SizedBox(
      width: widget.element.size.width + widget.element.iconSize,
      height: widget.element.size.height + widget.element.iconSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          element,
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: widget.element.iconSize,
              height: widget.element.iconSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
              ),
              // padding: const EdgeInsets.all(2),
              child: Center(
                child: Text(
                  widget.element.icon,
                  style: TextStyle(
                    fontSize: widget.element.iconSize / 2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          )
        ],
      ),
    );

    if (widget.element.isDraggable && widget.canDrag) {
      element = _buildDraggableWidget(element);
    }

    var tapLocation = Offset.zero;
    var secondaryTapDownPos = Offset.zero;
    element = GestureDetector(
      onTapDown: (details) => tapLocation = details.globalPosition,
      onSecondaryTapDown: (details) =>
          secondaryTapDownPos = details.globalPosition,
      onTap: () {
        widget.onElementPressed?.call(context, tapLocation);
      },
      onSecondaryTap: () {
        widget.onElementSecondaryTapped?.call(context, secondaryTapDownPos);
      },
      onLongPress: () {
        widget.onElementLongPressed?.call(context, tapLocation);
      },
      onSecondaryLongPress: () {
        widget.onElementSecondaryLongTapped?.call(context, secondaryTapDownPos);
      },
      child: element,
    );

    // return element;

    return Transform(
      transform: Matrix4.identity()
        ..translateByVector3(
            Vector3(widget.element.position.dx, widget.element.position.dy, 0)),
      child: element,
    );
  }

  Widget _buildDraggableWidget(Widget element) {
    final scale = widget.dashboard.zoomFactor;
    return Listener(
      onPointerDown: (event) {
        delta = event.localPosition;
      },
      child: Draggable<NodeElement>(
        data: widget.element,
        childWhenDragging: const SizedBox.shrink(),
        feedback: Material(
          color: Colors.transparent,
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.topLeft,
            child: element,
          ),
        ),
        maxSimultaneousDrags: 1,
        child: element,
        onDragUpdate: (details) {
          final currentScale = widget.dashboard.zoomFactor;
          widget.element.changePosition(
            widget.element.position + details.delta / currentScale,
          );
        },
      ),
    );
  }
}
