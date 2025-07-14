// ignore: directives_ordering
import 'dart:math';

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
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
  /// Điều khiển animation khi di chuyển giữa các node trong mind map
  late AnimationController _animationController;

  /// Điều khiển các phép biến đổi (scale, translate) của InteractiveViewer
  final _transformationController = TransformationController();

  /// Cho phép hoặc vô hiệu hóa tính năng kéo thả node
  /// Được sử dụng khi có nhiều hơn 1 điểm chạm (multi-touch)
  final isDragEnabled = ValueNotifier<bool>(true);

  /// Lưu trữ animation hiện tại của ma trận biến đổi
  Animation<Matrix4>? animation;

  /// Kích thước của widget mind map, được cập nhật từ LayoutBuilder
  late Size size;

  /// Điểm trung tâm của viewport khi bắt đầu animation
  Offset? _startViewportCenter;

  /// Hệ số zoom ban đầu khi bắt đầu animation
  double _startScale = 1.0;

  /// Hệ số zoom đích khi kết thúc animation
  double _targetScale = 1.0;

  /// Vị trí bắt đầu trong không gian scene khi bắt đầu animation
  Offset? _startPosition;

  /// Vị trí đích trong không gian scene khi kết thúc animation
  Offset? _targetPosition;

  /// Đường cong easing áp dụng cho animation
  /// easeOutQuint giúp animation chậm dần khi tiến gần đến điểm đích
  Curve _curve = Curves.easeOutQuint;

  /// Lưu hệ số scale đã áp dụng từ lần scale trước để tính toán delta mới
  double _oldScaleUpdateDelta1 = 0;

  /// Key để truy cập grid background trong widget tree
  final gridKey = GlobalKey();

  /// Vị trí chạm ban đầu khi người dùng tap xuống (primary touch)
  var tapDownPos = Offset.zero;

  /// Vị trí chạm ban đầu khi người dùng tap xuống bằng chuột phải hoặc secondary touch
  var secondaryTapDownPos = Offset.zero;

  /// Số lượng điểm chạm hiện tại trên màn hình (dùng để xác định multi-touch)
  int _pointCount = 0;

  /// Hệ số zoom khi phóng to để xem chi tiết node (1.2 = zoom in 20%)
  double _zoomInScale = 1.2;

  /// Hệ số scale ban đầu khi khởi tạo mind map
  final initialScale = 1.0;

  @override
  void initState() {
    super.initState();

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
      widget.controller.setZoomFactor(initialScale);
      final center = size.center(Offset.zero);
      _transformationController.value = composeMatrixFromOffsets(
        scale: initialScale,
        translate: center,
        anchor: center,
      );
      widget.controller.moveToRootElement();
    });

    _animationController = AnimationController(vsync: this);

    _animationController.addListener(_animationTick);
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

    return Listener(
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
          ListenableBuilder(
            listenable: widget.controller.backgroundParams,
            builder: (context, snapshot) {
              return Container(
                color: widget.controller.backgroundParams.backgroundColor,
                child: LayoutBuilder(builder: (
                  context,
                  constraints,
                ) {
                  size = constraints.biggest;
                  return InteractiveViewer(
                    transformationController: _transformationController,
                    // minScale: 0.3,
                    // maxScale: 1.2,
                    scaleEnabled: false,
                    panEnabled: false,
                    boundaryMargin: const EdgeInsets.all(double.infinity),
                    onInteractionStart: _onInteractionStart,
                    onInteractionUpdate: (details) {
                      if (details.scale != 1) {
                        widget.controller.setZoomFactor(
                          details.scale + _oldScaleUpdateDelta1,
                          focalPoint: details.focalPoint,
                        );
                      }
                      widget.controller.setDashboardPosition(
                        widget.controller.position + details.focalPointDelta,
                      );
                      for (var i = 0;
                          i < widget.controller.elements.length;
                          i++) {
                        widget.controller.elements[i].position +=
                            details.focalPointDelta;
                      }
                      widget.controller.backgroundParams.offset =
                          details.focalPointDelta;
                      setState(() {});
                    },
                    onInteractionEnd: _onInteractionEnd,
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        // Draw the grid
                        Positioned.fill(
                          child: GestureDetector(
                            onTapDown: (details) {
                              tapDownPos = details.localPosition;

                              print("[MindMap] tapDownPos: $tapDownPos");
                            },
                            onSecondaryTapDown: (details) {
                              secondaryTapDownPos = details.localPosition;
                            },
                            onTap: widget.onDashboardTapped == null
                                ? null
                                : () => widget.onDashboardTapped!(
                                      gridKey.currentContext!,
                                      tapDownPos,
                                    ),
                            onLongPress: widget.onDashboardLongTapped == null
                                ? null
                                : () => widget.onDashboardLongTapped!(
                                      gridKey.currentContext!,
                                      tapDownPos,
                                    ),
                            onSecondaryTap: () {
                              widget.onDashboardSecondaryTapped?.call(
                                gridKey.currentContext!,
                                secondaryTapDownPos,
                              );
                            },
                            onSecondaryLongPress: () {
                              widget.onDashboardSecondaryLongTapped?.call(
                                gridKey.currentContext!,
                                secondaryTapDownPos,
                              );
                            },
                            child: Container(
                              color: Colors.transparent,
                            ),
                          ),
                        ),

                        for (int i = 0;
                            i < widget.controller.elements.length;
                            i++)
                          for (int n = 0;
                              n < widget.controller.elements[i].next.length;
                              n++)
                            DrawArrow(
                              key: UniqueKey(),
                              srcElement: widget.controller.elements[i],
                              destElement: widget.controller.elements[
                                  widget.controller.findElementIndexById(
                                widget.controller.elements[i].next[n]
                                    .destElementId,
                              )],
                              arrowParams: widget
                                  .controller.elements[i].next[n].arrowParams,
                            ),

                        /// Draw elements
                        for (int i = 0;
                            i < widget.controller.elements.length;
                            i++)
                          ValueListenableBuilder(
                            valueListenable: isDragEnabled,
                            builder: (context, value, child) {
                              return ElementWidget(
                                key: UniqueKey(),
                                dashboard: widget.controller,
                                element:
                                    widget.controller.elements.elementAt(i),
                                canDrag: value,
                                onElementPressed:
                                    widget.onElementPressed == null
                                        ? null
                                        : (context, position) {
                                            final element = widget
                                                .controller.elements
                                                .elementAt(i);

                                            widget.onElementPressed!(
                                              context,
                                              element.position,
                                              element,
                                            );

                                            _animateToElement(
                                              element,
                                              scale: 1.0,
                                            );
                                          },
                                onElementSecondaryTapped:
                                    widget.onElementSecondaryTapped == null
                                        ? null
                                        : (context, position) =>
                                            widget.onElementSecondaryTapped!(
                                              context,
                                              position,
                                              widget.controller.elements
                                                  .elementAt(i),
                                            ),
                                onElementLongPressed:
                                    widget.onElementLongPressed == null
                                        ? null
                                        : (context, position) =>
                                            widget.onElementLongPressed!(
                                              context,
                                              position,
                                              widget.controller.elements
                                                  .elementAt(i),
                                            ),
                                onElementSecondaryLongTapped: widget
                                            .onElementSecondaryLongTapped ==
                                        null
                                    ? null
                                    : (context, position) =>
                                        widget.onElementSecondaryLongTapped!(
                                          context,
                                          position,
                                          widget.controller.elements
                                              .elementAt(i),
                                        ),
                              );
                            },
                          )
                      ],
                    ),
                  );
                }),
              );
            },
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
                    widget.controller
                        .setZoomFactor(1.2 * widget.controller.zoomFactor);
                  },
                  icon: const Icon(Icons.zoom_in),
                ),
                IconButton(
                  onPressed: () {
                    widget.controller
                        .setZoomFactor(widget.controller.zoomFactor / 1.2);
                  },
                  icon: const Icon(Icons.zoom_out),
                ),
                IconButton(
                  onPressed: () {
                    _animateToElement(
                      widget.controller.elements.first,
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
                    _moveToNextElement();
                  },
                  icon: Icon(
                    Icons.arrow_right,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _animationTick() {
    // Kiểm tra xem các giá trị cần thiết đã được khởi tạo chưa
    if (_startViewportCenter == null ||
        _startPosition == null ||
        _targetPosition == null) return;

    // Tính toán tiến trình animation sau khi đã áp dụng đường cong easing
    final progress = _curve.transform(_animationController.value);

    // Lấy hệ số zoom hiện tại từ controller
    final currentFactor = widget.controller.zoomFactor;

    // Tính toán scale tương đối so với zoom factor hiện tại
    // Điều này cho phép animation scale hoạt động mượt mà ngay cả khi zoom factor thay đổi
    double currentScale = ui.lerpDouble(
        _startScale / currentFactor, _targetScale / currentFactor, progress)!;

    // Nội suy tuyến tính giữa vị trí bắt đầu và kết thúc theo tiến trình animation
    final currentPosition = Offset(
      ui.lerpDouble(_startPosition!.dx, _targetPosition!.dx, progress)!,
      ui.lerpDouble(_startPosition!.dy, _targetPosition!.dy, progress)!,
    );

    // Tính toán vị trí dịch chuyển của transform để giữ điểm đích ở trung tâm viewport
    // Công thức: center - (position * scale) đảm bảo đối tượng đích luôn nằm ở trung tâm
    final center = size.center(Offset.zero);
    final adjustedPosition = Offset(
        center.dx - (currentPosition.dx * currentScale),
        center.dy - (currentPosition.dy * currentScale));

    // Log thông tin debug để theo dõi quá trình animation
    print(
        "[MindMap] adjustedPosition: $adjustedPosition, currentScale: $currentScale, zoom factor: ${widget.controller.zoomFactor}");

    // Áp dụng cả hai biến đổi (scale và translate) vào transformation controller
    _transformationController.value = composeMatrixFromOffsets(
      scale: currentScale,
      translate: adjustedPosition,
      anchor: Offset.zero,
    );

    // Xử lý khi animation kết thúc
    if (_animationController.value == 1.0) {
      // Tính toán offset cần áp dụng để giữ đối tượng đích ở trung tâm
      final offset = center - _targetPosition!;

      // Áp dụng offset cho tất cả các node để giữ nguyên vị trí tương đối
      for (var element in widget.controller.elements) {
        element.position += offset;
      }

      // Cập nhật offset cho background grid để duy trì tính nhất quán
      widget.controller.backgroundParams.offset = offset;

      // Áp dụng hệ số zoom cuối cùng cho controller
      widget.controller.setZoomFactor(_targetScale);

      // Reset transformation về identity matrix để tránh hiệu ứng stack transform
      // Các phép biến đổi đã được áp dụng trực tiếp lên các element
      _transformationController.value = Matrix4.identity();

      // Xóa các giá trị tạm thời để đánh dấu animation đã kết thúc
      _startPosition = null;
      _targetPosition = null;

      // Cập nhật UI
      setState(() {});
    }
  }

  NavigationState _navState = NavigationState.root;
  int _currentLevel1Index = -1;
  List<NodeElement> _level1Nodes = [];
  NodeElement? _rootNode;

  /// Di chuyển lần lượt qua các node trong mind map theo thứ tự có cấu trúc.
  ///
  /// Flow hoạt động:
  /// 1. Root node: Bắt đầu từ node gốc (root)
  /// 2. Level 1 node: Di chuyển đến node cấp 1 (con trực tiếp của root)
  /// 3. Xem các node con:
  ///    - Nếu node cấp 1 có con: Tính toán offset dựa trên vị trí tương đối với root
  ///      + Nếu node nằm bên trái root: Di chuyển view lệch phải để các node con hiện ở bên trái
  ///      + Nếu node nằm bên phải root: Di chuyển view lệch trái để các node con hiện ở bên phải
  ///      + Tương tự cho trên/dưới
  ///    - Nếu node không có con: Bỏ qua bước này, tiếp tục với node cấp 1 tiếp theo
  /// 4. Quay lại bước 2 với node cấp 1 tiếp theo cho đến khi hết
  /// 5. Khi duyệt hết tất cả node cấp 1, quay lại root node và bắt đầu lại
  ///
  /// Các trạng thái:
  /// - NavigationState.root: Đang xem root node
  /// - NavigationState.level1: Đang xem node cấp 1
  /// - NavigationState.viewChildren: Đang xem node cấp 1 và các node con của nó
  void _moveToNextElement() {
    // Khởi tạo dữ liệu nếu lần đầu chạy
    if (_rootNode == null) {
      // Tìm root node
      _rootNode = widget.controller.elements.firstWhere(
        (element) => element.isRoot,
        orElse: () => widget.controller.elements.first,
      );

      // Lấy danh sách các node cấp 1
      _level1Nodes = widget.controller.elements
          .where((element) => element.data.parentId == _rootNode!.id)
          .toList()
        ..sort((a, b) => a.order.compareTo(b.order));

      _navState = NavigationState.root;
    }

    switch (_navState) {
      case NavigationState.root:
        // Di chuyển đến root node
        _animateToElement(
          _rootNode!,
          scale: _zoomInScale,
        );

        // Chuyển sang trạng thái duyệt node cấp 1
        _navState = NavigationState.level1;
        _currentLevel1Index = 0;
        break;

      case NavigationState.level1:
        // Kiểm tra nếu đã duyệt hết các node cấp 1
        if (_currentLevel1Index >= _level1Nodes.length) {
          // Reset về root node và bắt đầu lại
          _navState = NavigationState.root;
          _currentLevel1Index = -1;
          _moveToNextElement();
          return;
        }

        // Lấy node cấp 1 hiện tại
        final currentNode = _level1Nodes[_currentLevel1Index];

        // Trước tiên, luôn di chuyển đến node cấp 1
        _animateToElement(
          currentNode,
          scale: _zoomInScale,
        );

        // Tìm các node con để kiểm tra
        final childNodes = widget.controller.elements.where((element) {
          if (element.isRoot | element.next.isEmpty) return false;
          return element.next.first.destElementId == currentNode.id;
        }).toList();

        // Nếu có node con, chuyển sang trạng thái xem các node con
        // Nếu không có node con, chuyển sang node cấp 1 tiếp theo
        if (childNodes.isNotEmpty) {
          _navState = NavigationState.viewChildren;
        } else {
          _currentLevel1Index++; // Di chuyển đến node tiếp theo
        }
        break;

      case NavigationState.viewChildren:
        // Lấy node cấp 1 hiện tại
        final currentNode = _level1Nodes[_currentLevel1Index];

        // Tìm các node con

        // Xác định vị trí của node so với root
        final isLeftOfRoot = currentNode.position.dx < _rootNode!.position.dx;
        final distanceX =
            (currentNode.position.dx - _rootNode!.position.dx).abs();

        final isAboveRoot = currentNode.position.dy < _rootNode!.position.dy;

        final distanceY =
            (currentNode.position.dy - _rootNode!.position.dy).abs();

        debugPrint(
            "MINDMAP _moveToNextElement DistanceX: $distanceX, DistanceY: $distanceY");

        // Tính toán offset dựa trên vị trí tương đối
        double offsetX = 0;
        double offsetY = 0;

        final orientation = widget.controller.config.orientation;

        if (isLeftOfRoot) {
          // if ()
          // Nếu node nằm bên trái root, di chuyển view để node lệch phải
          offsetX = -(distanceX +
              currentNode.size.width / 3); // Điều chỉnh theo nhu cầu
        } else {
          // Nếu node nằm bên phải root, di chuyển view để node lệch trái
          offsetX =
              distanceX + currentNode.size.width / 3; // Điều chỉnh theo nhu cầu
        }

        if (orientation == TreeLayoutOrientation.topBottom ||
            orientation == TreeLayoutOrientation.bottomTop) {
          offsetX = 0;
        }

        if (isAboveRoot) {
          // Nếu node nằm phía trên root, di chuyển view để node lệch xuống
          offsetY = -(distanceY +
              currentNode.size.height / 3); // Điều chỉnh theo nhu cầu
        } else {
          // Nếu node nằm phía dưới root, di chuyển view để node lệch lên
          offsetY = distanceY +
              currentNode.size.height / 3; // Điều chỉnh theo nhu cầu
        }

        if (orientation == TreeLayoutOrientation.leftRight ||
            orientation == TreeLayoutOrientation.rightLeft) {
          offsetY = 0;
        }

        // Tính toán vị trí mới
        final centerX =
            currentNode.position.dx + currentNode.size.width / 2 + offsetX;
        final centerY =
            currentNode.position.dy + currentNode.size.height / 2 + offsetY;

        // Animate đến vị trí đã điều chỉnh để nhìn thấy các node con
        _animateToPosition(
          dx: centerX,
          dy: centerY,
          scale: 0.75,
          // curve: _curve,
        );

        // Chuyển sang node level 1 tiếp theo
        _currentLevel1Index++;
        _navState = NavigationState.level1;
        break;
    }
  }

  void _animateToElement(
    NodeElement element, {
    double scale = 1.0,
  }) {
    // _targetElement = element;

    _animateToPosition(
      dx: element.position.dx + element.size.width / 2,
      dy: element.position.dy + element.size.height / 2,
      scale: scale,
    );
  }

  void _animateToPosition({
    double dx = 0,
    double dy = 0,
    double scale = 1.0,
  }) {
    if (_animationController.isAnimating) {
      _animationController.stop();
    }

    // _targetScale = math.max(scale, _startScale);
    _targetScale = scale;

    // Lưu lại vị trí hiện tại của viewport
    _startViewportCenter = Offset(
      size.width / 2,
      size.height / 2,
    );

    // Lấy vị trí hiện tại trong không gian scene
    final center = size.center(Offset.zero);
    final currentViewportCenter = _transformationController.toScene(center);
    _startPosition = Offset(currentViewportCenter.dx, currentViewportCenter.dy);

    // Tính toán vị trí đích là center của element
    _targetPosition = Offset(
      dx,
      dy,
    );

    _startScale = widget.controller.zoomFactor;

    // Cấu hình animation
    _animationController.duration = const Duration(milliseconds: 500);

    _animationController.forward(from: 0);
  }

  // Stop a running reset to home transform animation.
  void _animationStop() {
    _animationController.stop();

    animation = null;
    _animationController.reset();
  }

  void _onInteractionStart(ScaleStartDetails details) {
    // If the user tries to cause a transformation while the reset animation is
    // running, cancel the reset animation.
    if (_animationController.status == AnimationStatus.forward) {
      _animationStop();
    }
  }

  void _onInteractionEnd(ScaleEndDetails details) {
    // Áp dụng cùng logic với animation kết thúc:
    // Tính toán offset hiện tại trong không gian viewport
    final center = size.center(Offset.zero);
    final currentViewportCenter = _transformationController.toScene(center);

    // Tính toán offset cần áp dụng để giữ nguyên vị trí hiện tại
    final offset =
        center - Offset(currentViewportCenter.dx, currentViewportCenter.dy);

    // Cập nhật vị trí của tất cả các node
    for (var element in widget.controller.elements) {
      element.position += offset;
    }

    // Cập nhật grid background
    widget.controller.backgroundParams.offset = offset;

    // Reset transformation về identity
    _transformationController.value = Matrix4.identity();

    _oldScaleUpdateDelta1 = widget.controller.zoomFactor - 1;
    setState(() {});
  }

  @override
  void dispose() {
    _animationController.dispose();
    _animationController.removeListener(_animationTick);
    widget.controller.removeListener(_elementChanged);
    if (widget.onScaleUpdate != null) {
      widget.controller.backgroundParams.removeOnScaleUpdateListener(
        widget.onScaleUpdate!,
      );
    }
    isDragEnabled.dispose();
    super.dispose();
  }
}

Matrix4 composeMatrixFromOffsets({
  double scale = 1.0,
  double rotation = 0,
  Offset translate = Offset.zero,
  Offset anchor = Offset.zero,
}) {
  final double c = cos(rotation) * scale;
  final double s = sin(rotation) * scale;
  final double dx = translate.dx - c * anchor.dx + s * anchor.dy;
  final double dy = translate.dy - s * anchor.dx - c * anchor.dy;
  return Matrix4(c, s, 0, 0, -s, c, 0, 0, 0, 0, 1, 0, dx, dy, 0, 1);
}

// Định nghĩa các trạng thái duyệt
enum NavigationState {
  root, // Đang xem root node
  level1, // Đang xem node cấp 1
  viewChildren, // Đang xem các node con của node cấp 1 hiện tại
}
