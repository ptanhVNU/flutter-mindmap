import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

/// Arrow style enumeration
enum ArrowStyle {
  /// A curved arrow which points nicely to each handlers
  curve,
}

/// Arrow parameters used by [DrawArrow] widget
class ArrowParams extends ChangeNotifier {
  ///
  ArrowParams({
    this.thickness = 5,
    this.headRadius = 6,
    double tailLength = 25.0,
    this.color = Colors.black,
    this.style = ArrowStyle.curve,
    this.tension = 1.0,
    this.startArrowPosition = Alignment.center,
    this.endArrowPosition = Alignment.center,
  }) : _tailLength = tailLength;

  /// Arrow thickness.
  double thickness;

  /// The radius of arrow tip.
  double headRadius;

  /// Arrow color.
  final Color color;

  /// The start position alignment.
  final Alignment startArrowPosition;

  /// The end position alignment.
  final Alignment endArrowPosition;

  /// The tail length of the arrow.
  double _tailLength;

  /// The style of the arrow.
  ArrowStyle? style;

  /// The curve tension for pivot points when using [ArrowStyle.segmented].
  /// 0 means no curve on segments.
  double tension;

  ///
  ArrowParams copyWith({
    double? thickness,
    Color? color,
    ArrowStyle? style,
    double? tension,
    Alignment? startArrowPosition,
    Alignment? endArrowPosition,
  }) {
    return ArrowParams(
      thickness: thickness ?? this.thickness,
      color: color ?? this.color,
      style: style ?? this.style,
      tension: tension ?? this.tension,
      startArrowPosition: startArrowPosition ?? this.startArrowPosition,
      endArrowPosition: endArrowPosition ?? this.endArrowPosition,
    );
  }

  ///
  void setScale(double currentZoom, double factor) {
    thickness = thickness / currentZoom * factor;
    headRadius = headRadius / currentZoom * factor;
    _tailLength = _tailLength / currentZoom * factor;
    notifyListeners();
  }

  ///
  double get tailLength => _tailLength;
}

// /// Notifier to update arrows position, starting/ending points and params
// class DrawingArrow extends ChangeNotifier {
//   DrawingArrow._();

//   /// Singleton instance of this.
//   static final instance = DrawingArrow._();

//   /// Arrow parameters.
//   ArrowParams params = ArrowParams();

//   /// Sets the parameters.
//   void setParams(ArrowParams params) {
//     this.params = params;
//     notifyListeners();
//   }

//   /// Starting arrow offset.
//   Offset from = Offset.zero;

//   ///
//   void setFrom(Offset from) {
//     this.from = from;
//     notifyListeners();
//   }

//   /// Ending arrow offset.
//   Offset to = Offset.zero;

//   ///
//   void setTo(Offset to) {
//     this.to = to;
//     notifyListeners();
//   }

//   ///
//   bool isZero() {
//     return from == Offset.zero && to == Offset.zero;
//   }

//   ///
//   void reset() {
//     params = ArrowParams();
//     from = Offset.zero;
//     to = Offset.zero;
//     notifyListeners();
//   }
// }

/// Draw arrow from [srcElement] to [destElement]
/// using [arrowParams] parameters
class DrawArrow extends StatefulWidget {
  ///
  DrawArrow({
    required this.srcElement,
    required this.destElement,
    ArrowParams? arrowParams,
    super.key,
  }) : arrowParams = arrowParams ?? ArrowParams();

  ///
  final ArrowParams arrowParams;

  ///
  final NodeElement srcElement;

  ///
  final NodeElement destElement;

  @override
  State<DrawArrow> createState() => _DrawArrowState();
}

class _DrawArrowState extends State<DrawArrow> {
  @override
  void initState() {
    super.initState();
    widget.srcElement.addListener(_elementChanged);
    widget.destElement.addListener(_elementChanged);
  }

  @override
  void dispose() {
    widget.srcElement.removeListener(_elementChanged);
    widget.destElement.removeListener(_elementChanged);
    super.dispose();
  }

  void _elementChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Calculate connection points with zoom factor consideration
    var from = Offset.zero;
    var to = Offset.zero;

    from = Offset(
      widget.srcElement.position.dx +
          widget.srcElement.iconSize / 2.0 +
          (widget.srcElement.size.width *
              ((widget.arrowParams.startArrowPosition.x + 1) / 2)),
      widget.srcElement.position.dy +
          widget.srcElement.iconSize / 2.0 +
          (widget.srcElement.size.height *
              ((widget.arrowParams.startArrowPosition.y + 1) / 2)),
    );
    to = Offset(
      widget.destElement.position.dx +
          widget.destElement.iconSize / 2.0 +
          (widget.destElement.size.width *
              ((widget.arrowParams.endArrowPosition.x + 1) / 2)),
      widget.destElement.position.dy +
          widget.destElement.iconSize / 2.0 +
          (widget.destElement.size.height *
              ((widget.arrowParams.endArrowPosition.y + 1) / 2)),
    );

    return RepaintBoundary(
      child: Builder(
        builder: (context) {
          return CustomPaint(
            painter: ArrowPainter(
              params: widget.arrowParams,
              from: from,
              to: to,
            ),
            child: Container(),
          );
        },
      ),
    );
  }
}

/// Paint the arrow connection taking in count the
/// [ArrowParams.startArrowPosition] and
/// [ArrowParams.endArrowPosition] alignment.
class ArrowPainter extends CustomPainter {
  ///
  ArrowPainter({
    required this.params,
    required this.from,
    required this.to,
  });

  ///
  final ArrowParams params;

  ///
  final Offset from;

  ///
  final Offset to;

  ///
  final Path path = Path();

  ///
  final List<List<Offset>> lines = [];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeWidth = params.thickness;

    drawCubicCurve(canvas, paint);

    paint
      ..color = params.color
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, paint);
  }

  /// Draw a segmented line with a tension between points.
  void drawLine() {
    final points = [from];
    // for (final pivot in pivots) {
    //   points.add(pivot.pivot);
    // }
    points.add(to);

    path.moveTo(points.first.dx, points.first.dy);

    for (var i = 0; i < points.length - 1; i++) {
      final p0 = (i > 0) ? points[i - 1] : points[0];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = (i != points.length - 2) ? points[i + 2] : p2;

      final cp1x = p1.dx + (p2.dx - p0.dx) / 6 * params.tension;
      final cp1y = p1.dy + (p2.dy - p0.dy) / 6 * params.tension;

      final cp2x = p2.dx - (p3.dx - p1.dx) / 6 * params.tension;
      final cp2y = p2.dy - (p3.dy - p1.dy) / 6 * params.tension;

      path.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.dx, p2.dy);
    }
  }

  /// Draw a rectangular line
  void drawRectangularLine(Canvas canvas, Paint paint) {
    // calculating offsetted pivot
    var pivot1 = Offset(from.dx, from.dy);
    if (params.startArrowPosition.y == 1) {
      pivot1 = Offset(from.dx, from.dy + params.tailLength);
    } else if (params.startArrowPosition.y == -1) {
      pivot1 = Offset(from.dx, from.dy - params.tailLength);
    }

    final pivot2 = Offset(to.dx, pivot1.dy);

    path
      ..moveTo(from.dx, from.dy)
      ..lineTo(pivot1.dx, pivot1.dy)
      ..lineTo(pivot2.dx, pivot2.dy)
      ..lineTo(to.dx, to.dy);

    lines.addAll([
      [from, pivot2],
      [pivot2, to],
    ]);
  }

  /// Draws a curve starting/ending the handler linearly from the center
  /// of the element.
  void drawCurve(Canvas canvas, Paint paint) {
    var distance = 0.0;

    var dx = 0.0;
    var dy = 0.0;

    final p0 = Offset(from.dx, from.dy);
    final p4 = Offset(to.dx, to.dy);
    distance = (p4 - p0).distance / 3;

    // checks for the arrow direction
    if (params.startArrowPosition.x > 0) {
      dx = distance;
    } else if (params.startArrowPosition.x < 0) {
      dx = -distance;
    }
    if (params.startArrowPosition.y > 0) {
      dy = distance;
    } else if (params.startArrowPosition.y < 0) {
      dy = -distance;
    }
    final p1 = Offset(from.dx + dx, from.dy + dy);
    dx = 0;
    dy = 0;

    // checks for the arrow direction
    if (params.endArrowPosition.x > 0) {
      dx = distance;
    } else if (params.endArrowPosition.x < 0) {
      dx = -distance;
    }
    if (params.endArrowPosition.y > 0) {
      dy = distance;
    } else if (params.endArrowPosition.y < 0) {
      dy = -distance;
    }
    final p3 = params.endArrowPosition == Alignment.center
        ? Offset(to.dx, to.dy)
        : Offset(to.dx + dx, to.dy + dy);
    final p2 = Offset(
      p1.dx + (p3.dx - p1.dx) / 2,
      p1.dy + (p3.dy - p1.dy) / 2,
    );

    path
      ..moveTo(p0.dx, p0.dy)
      ..conicTo(p1.dx, p1.dy, p2.dx, p2.dy, 1)
      ..conicTo(p3.dx, p3.dy, p4.dx, p4.dy, 1);
  }

  /// Draws a cubic curve with better curvature control
  void drawCubicCurve(Canvas canvas, Paint paint) {
    final p0 = Offset(from.dx, from.dy);
    final p3 = Offset(to.dx, to.dy);

    // Tính khoảng cách và chiều của đường thẳng từ p0 đến p3
    final totalDistance = (p3 - p0).distance;
    final isHorizontalDominant = (p3.dx - p0.dx).abs() > (p3.dy - p0.dy).abs();

    // Điều chỉnh độ cong dựa trên khoảng cách
    final curveFactor =
        params.tension * 0.5; // Sử dụng tension để điều chỉnh độ cong
    final controlDistance = totalDistance * curveFactor;

    // Xác định điểm điều khiển p1 và p2
    Offset p1, p2;

    // Xử lý đặc biệt cho các trường hợp mũi tên theo hướng cụ thể
    if (isHorizontalDominant) {
      // Mũi tên nằm ngang (trái-phải hoặc phải-trái)
      if (p0.dx < p3.dx) {
        // Từ trái sang phải
        p1 = Offset(p0.dx + controlDistance, p0.dy);
        p2 = Offset(p3.dx - controlDistance, p3.dy);
      } else {
        // Từ phải sang trái
        p1 = Offset(p0.dx - controlDistance, p0.dy);
        p2 = Offset(p3.dx + controlDistance, p3.dy);
      }
    } else {
      // Mũi tên nằm dọc (trên-dưới hoặc dưới-trên)
      if (p0.dy < p3.dy) {
        // Từ trên xuống dưới
        p1 = Offset(p0.dx, p0.dy + controlDistance);
        p2 = Offset(p3.dx, p3.dy - controlDistance);
      } else {
        // Từ dưới lên trên
        p1 = Offset(p0.dx, p0.dy - controlDistance);
        p2 = Offset(p3.dx, p3.dy + controlDistance);
      }
    }

    // Điều chỉnh thêm dựa trên vị trí bắt đầu và kết thúc
    if (params.startArrowPosition != Alignment.center) {
      final offsetFactor = totalDistance * 0.1;
      if (params.startArrowPosition.x > 0)
        p1 = Offset(p1.dx + offsetFactor, p1.dy);
      if (params.startArrowPosition.x < 0)
        p1 = Offset(p1.dx - offsetFactor, p1.dy);
      if (params.startArrowPosition.y > 0)
        p1 = Offset(p1.dx, p1.dy + offsetFactor);
      if (params.startArrowPosition.y < 0)
        p1 = Offset(p1.dx, p1.dy - offsetFactor);
    }

    if (params.endArrowPosition != Alignment.center) {
      final offsetFactor = totalDistance * 0.1;
      if (params.endArrowPosition.x > 0)
        p2 = Offset(p2.dx + offsetFactor, p2.dy);
      if (params.endArrowPosition.x < 0)
        p2 = Offset(p2.dx - offsetFactor, p2.dy);
      if (params.endArrowPosition.y > 0)
        p2 = Offset(p2.dx, p2.dy + offsetFactor);
      if (params.endArrowPosition.y < 0)
        p2 = Offset(p2.dx, p2.dy - offsetFactor);
    }

    // Xử lý trường hợp đường thẳng chéo (điều chỉnh p1 và p2 để tạo đường cong tự nhiên)
    if (!isHorizontalDominant && (p3.dx - p0.dx).abs() > totalDistance * 0.1) {
      final xOffset = (p3.dx - p0.dx) * 0.3;
      p1 = Offset(p1.dx + xOffset, p1.dy);
      p2 = Offset(p2.dx - xOffset, p2.dy);
    }

    // Vẽ đường cong sử dụng cubicTo
    path
      ..moveTo(p0.dx, p0.dy)
      ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, p3.dx, p3.dy);
  }

  @override
  bool shouldRepaint(ArrowPainter oldDelegate) {
    return oldDelegate.from != from ||
        oldDelegate.to != to ||
        oldDelegate.params.color != params.color ||
        oldDelegate.params.thickness != params.thickness;
  }

  @override
  bool? hitTest(Offset position) => false;
}

/// Renders all mindmap connections in a single [CustomPaint] pass.
class ConnectionsLayer extends StatefulWidget {
  /// Creates a batched connections layer for [controller].
  const ConnectionsLayer({
    required this.controller,
    super.key,
  });

  /// The mindmap controller whose elements and connections are painted.
  final MindMapController controller;

  @override
  State<ConnectionsLayer> createState() => _ConnectionsLayerState();
}

class _ConnectionsLayerState extends State<ConnectionsLayer> {
  final _repaintNotifier = ValueNotifier<int>(0);
  final Set<NodeElement> _subscribedElements = {};

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
    _syncElementListeners();
  }

  @override
  void didUpdateWidget(ConnectionsLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _clearElementListeners();
      widget.controller.addListener(_onControllerChanged);
      _syncElementListeners();
    }
  }

  void _onControllerChanged() {
    _syncElementListeners();
    _repaintNotifier.value++;
  }

  void _onElementChanged() {
    _repaintNotifier.value++;
  }

  void _syncElementListeners() {
    final current = widget.controller.elements.toSet();
    final removed = _subscribedElements.difference(current);
    for (final el in removed) {
      el.removeListener(_onElementChanged);
      _subscribedElements.remove(el);
    }
    final added = current.difference(_subscribedElements);
    for (final el in added) {
      el.addListener(_onElementChanged);
      _subscribedElements.add(el);
    }
  }

  void _clearElementListeners() {
    for (final el in _subscribedElements) {
      el.removeListener(_onElementChanged);
    }
    _subscribedElements.clear();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _clearElementListeners();
    _repaintNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: ConnectionsPainter(
          controller: widget.controller,
          repaint: _repaintNotifier,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Paints all element-to-element cubic connections in a single canvas pass.
class ConnectionsPainter extends CustomPainter {
  ///
  ConnectionsPainter({
    required this.controller,
    super.repaint,
  });

  /// Controller containing the elements to connect.
  final MindMapController controller;

  @override
  void paint(Canvas canvas, Size size) {
    final elements = controller.elements;
    if (elements.isEmpty) return;

    final elementById = <String, NodeElement>{
      for (final el in elements) el.id: el,
    };

    final paint = Paint()..style = PaintingStyle.stroke;

    for (final src in elements) {
      if (src.next.isEmpty) continue;
      for (final conn in src.next) {
        final dest = elementById[conn.destElementId];
        if (dest == null) continue;

        final params = conn.arrowParams;
        final from = Offset(
          src.position.dx +
              src.iconSize / 2.0 +
              (src.size.width * ((params.startArrowPosition.x + 1) / 2)),
          src.position.dy +
              src.iconSize / 2.0 +
              (src.size.height * ((params.startArrowPosition.y + 1) / 2)),
        );
        final to = Offset(
          dest.position.dx +
              dest.iconSize / 2.0 +
              (dest.size.width * ((params.endArrowPosition.x + 1) / 2)),
          dest.position.dy +
              dest.iconSize / 2.0 +
              (dest.size.height * ((params.endArrowPosition.y + 1) / 2)),
        );

        paint
          ..color = params.color
          ..strokeWidth = params.thickness;

        final path = _buildCubicPath(from, to, params);
        canvas.drawPath(path, paint);
      }
    }
  }

  Path _buildCubicPath(Offset from, Offset to, ArrowParams params) {
    final totalDistance = (to - from).distance;
    final isHorizontalDominant = (to.dx - from.dx).abs() > (to.dy - from.dy).abs();
    final controlDistance = totalDistance * params.tension * 0.5;

    Offset p1;
    Offset p2;

    if (isHorizontalDominant) {
      if (from.dx < to.dx) {
        p1 = Offset(from.dx + controlDistance, from.dy);
        p2 = Offset(to.dx - controlDistance, to.dy);
      } else {
        p1 = Offset(from.dx - controlDistance, from.dy);
        p2 = Offset(to.dx + controlDistance, to.dy);
      }
    } else {
      if (from.dy < to.dy) {
        p1 = Offset(from.dx, from.dy + controlDistance);
        p2 = Offset(to.dx, to.dy - controlDistance);
      } else {
        p1 = Offset(from.dx, from.dy - controlDistance);
        p2 = Offset(to.dx, to.dy + controlDistance);
      }
    }

    if (params.startArrowPosition != Alignment.center) {
      final offsetFactor = totalDistance * 0.1;
      if (params.startArrowPosition.x > 0) p1 = Offset(p1.dx + offsetFactor, p1.dy);
      if (params.startArrowPosition.x < 0) p1 = Offset(p1.dx - offsetFactor, p1.dy);
      if (params.startArrowPosition.y > 0) p1 = Offset(p1.dx, p1.dy + offsetFactor);
      if (params.startArrowPosition.y < 0) p1 = Offset(p1.dx, p1.dy - offsetFactor);
    }

    if (params.endArrowPosition != Alignment.center) {
      final offsetFactor = totalDistance * 0.1;
      if (params.endArrowPosition.x > 0) p2 = Offset(p2.dx + offsetFactor, p2.dy);
      if (params.endArrowPosition.x < 0) p2 = Offset(p2.dx - offsetFactor, p2.dy);
      if (params.endArrowPosition.y > 0) p2 = Offset(p2.dx, p2.dy + offsetFactor);
      if (params.endArrowPosition.y < 0) p2 = Offset(p2.dx, p2.dy - offsetFactor);
    }

    if (!isHorizontalDominant && (to.dx - from.dx).abs() > totalDistance * 0.1) {
      final xOffset = (to.dx - from.dx) * 0.3;
      p1 = Offset(p1.dx + xOffset, p1.dy);
      p2 = Offset(p2.dx - xOffset, p2.dy);
    }

    return Path()
      ..moveTo(from.dx, from.dy)
      ..cubicTo(p1.dx, p1.dy, p2.dx, p2.dy, to.dx, to.dy);
  }

  @override
  bool shouldRepaint(ConnectionsPainter oldDelegate) {
    return oldDelegate.controller != controller;
  }

  @override
  bool? hitTest(Offset position) => false;
}
