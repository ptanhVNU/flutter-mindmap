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

/// Uses a CustomPainter to draw a grid with the given parameters
class GridBackground extends StatelessWidget {
  ///
  GridBackground({
    super.key,
    BackgroundParams? params,
  }) : params = params ?? BackgroundParams();

  /// Grid parameters
  final BackgroundParams params;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: params,
      builder: (context, _) {
        return RepaintBoundary(
          child: CustomPaint(
            size: Size(2000, 2000),
            painter: _GridBackgroundPainter(
              params: params,
              dx: params.offset.dx,
              dy: params.offset.dy,
            ),
          ),
        );
      },
    );
  }
}

class _GridBackgroundPainter extends CustomPainter {
  _GridBackgroundPainter({
    required this.params,
    required this.dx,
    required this.dy,
  });

  final BackgroundParams params;
  final double dx;
  final double dy;

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    final paint = Paint()..color = params.backgroundColor;

    canvas.drawRect(
      Rect.fromPoints(Offset.zero, Offset(size.width, size.height)),
      paint,
    );

    // grid
    // paint
    //   ..color = params.gridColor
    //   ..style = PaintingStyle.stroke;

    // // Calculate the starting points for x and y
    // final startX = dx % (params.gridSquare * params.secondarySquareStep);
    // final startY = dy % (params.gridSquare * params.secondarySquareStep);

    // // Calculate the number of lines to draw outside the visible area
    // const extraLines = 2;

    // // Draw vertical lines
    // for (var x = startX - extraLines * params.gridSquare;
    //     x < size.width + extraLines * params.gridSquare;
    //     x += params.gridSquare) {
    //   paint.strokeWidth = ((x - startX) / params.gridSquare).round() %
    //               params.secondarySquareStep ==
    //           0
    //       ? params.gridThickness * 2.0
    //       : params.gridThickness;
    //   canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    // }

    // // Draw horizontal lines
    // for (var y = startY - extraLines * params.gridSquare;
    //     y < size.height + extraLines * params.gridSquare;
    //     y += params.gridSquare) {
    //   paint.strokeWidth = ((y - startY) / params.gridSquare).round() %
    //               params.secondarySquareStep ==
    //           0
    //       ? params.gridThickness * 2.0
    //       : params.gridThickness;
    //   canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    // }
  }

  @override
  bool shouldRepaint(_GridBackgroundPainter oldDelegate) {
    debugPrint('shouldRepaint ${oldDelegate.dx} $dx ${oldDelegate.dy} $dy');
    return oldDelegate.dx != dx || oldDelegate.dy != dy;
  }
}
