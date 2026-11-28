import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Defines grid parameters.
class BackgroundParams extends ChangeNotifier {
  /// [gridSquare] is the raw size of the grid square when scale is 1
  BackgroundParams({
    double gridSquare = 20.0,
    this.gridThickness = 0.7,
    this.secondarySquareStep = 5,
    Color backgroundColor = const Color(0xFFF5F5F5),
    this.gridColor = Colors.black12,
    this.showGrid = false,
    void Function(double scale)? onScaleUpdate,
  }) : rawGridSquareSize = gridSquare {
    _backgroundColor = backgroundColor;
    if (onScaleUpdate != null) {
      _onScaleUpdateListeners.add(onScaleUpdate);
    }
  }

  /// Unscaled size of the grid square
  /// i.e. the size of the square when scale is 1
  final double rawGridSquareSize;

  /// Thickness of lines.
  final double gridThickness;

  /// How many vertical or horizontal lines to draw the marked lines.
  final int secondarySquareStep;

  /// Whether to render the background grid lines.
  final bool showGrid;

  /// Grid background color.
  late Color _backgroundColor;

  /// Grid lines color.
  final Color gridColor;

  /// offset to move the grid
  Offset _offset = Offset.zero;

  /// Scale of the grid.
  double scale = 1.0;

  /// get, set background color
  Color get backgroundColor => _backgroundColor;
  set backgroundColor(Color color) {
    if (_backgroundColor == color) return;
    _backgroundColor = color;
    notifyListeners();
  }

  /// Add listener for scaling
  void addOnScaleUpdateListener(void Function(double scale) listener) {
    _onScaleUpdateListeners.add(listener);
  }

  /// Remove listener for scaling
  void removeOnScaleUpdateListener(void Function(double scale) listener) {
    _onScaleUpdateListeners.remove(listener);
  }

  final List<void Function(double scale)> _onScaleUpdateListeners = [];

  ///
  set offset(Offset delta) {
    _offset += delta;
    notifyListeners();
  }

  ///
  void setScale(double factor, Offset focalPoint) {
    if (scale == factor) return;
    _offset = Offset(
      focalPoint.dx * (1 - factor),
      focalPoint.dy * (1 - factor),
    );
    scale = factor;

    for (final listener in _onScaleUpdateListeners) {
      listener(scale);
    }
    notifyListeners();
  }

  /// size of the grid square with scale applied
  double get gridSquare => rawGridSquareSize * scale;

  ///
  Offset get offset => _offset;
}

/// Viewport-filling background synchronized with [transformationListenable].
class MindMapBackground extends StatelessWidget {
  /// Creates a unified mindmap background.
  MindMapBackground({
    super.key,
    BackgroundParams? params,
    this.transformationListenable,
  }) : params = params ?? BackgroundParams();

  /// Background and grid parameters.
  final BackgroundParams params;

  /// Optional [TransformationController] matrix listenable to keep grid in sync.
  final ValueListenable<Matrix4>? transformationListenable;

  @override
  Widget build(BuildContext context) {
    final listenable = transformationListenable != null
        ? Listenable.merge([params, transformationListenable!])
        : params;

    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        isComplex: false,
        willChange: params.showGrid,
        painter: _MindMapBackgroundPainter(
          params: params,
          transformationListenable: transformationListenable,
          repaint: listenable,
        ),
      ),
    );
  }
}

/// Legacy alias kept for backwards compatibility.
class GridBackground extends MindMapBackground {
  ///
  GridBackground({
    super.key,
    super.params,
    super.transformationListenable,
  });
}

class _MindMapBackgroundPainter extends CustomPainter {
  _MindMapBackgroundPainter({
    required this.params,
    required this.transformationListenable,
    super.repaint,
  });

  final BackgroundParams params;
  final ValueListenable<Matrix4>? transformationListenable;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = params.backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      bgPaint,
    );

    if (!params.showGrid) return;

    final matrix = transformationListenable?.value;
    final dx = matrix != null ? matrix.storage[12] : params.offset.dx;
    final dy = matrix != null ? matrix.storage[13] : params.offset.dy;
    final currentScale =
        matrix != null ? matrix.getMaxScaleOnAxis() : params.scale;

    final gridSquare = params.rawGridSquareSize * currentScale;
    if (gridSquare <= 2.0) return;

    final paint = Paint()
      ..color = params.gridColor
      ..style = PaintingStyle.stroke;

    final step = gridSquare * params.secondarySquareStep;
    final startX = dx % step;
    final startY = dy % step;
    const extraLines = 2;

    for (var x = startX - extraLines * gridSquare;
        x < size.width + extraLines * gridSquare;
        x += gridSquare) {
      final isSecondary =
          ((x - startX) / gridSquare).round() % params.secondarySquareStep == 0;
      paint.strokeWidth =
          isSecondary ? params.gridThickness * 2.0 : params.gridThickness;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (var y = startY - extraLines * gridSquare;
        y < size.height + extraLines * gridSquare;
        y += gridSquare) {
      final isSecondary =
          ((y - startY) / gridSquare).round() % params.secondarySquareStep == 0;
      paint.strokeWidth =
          isSecondary ? params.gridThickness * 2.0 : params.gridThickness;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_MindMapBackgroundPainter oldDelegate) {
    return oldDelegate.params != params ||
        oldDelegate.transformationListenable != transformationListenable;
  }
}
