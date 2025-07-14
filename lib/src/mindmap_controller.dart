import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:flutter_mind_map/src/algorithm/tree.dart';

import 'package:uuid/uuid.dart';

/// Listener definition for a new connection
typedef ConnectionListener = void Function(
  NodeElement srcElement,
  NodeElement destElement,
);

/// Class to store all the scene elements.
/// This also acts as the controller to the flow_chart widget
/// It notifies changes to [MindMap]
class MindMapController extends ChangeNotifier {
  ///
  MindMapController({
    this.config = const MindMapConfig(),
    bool isDarkMode = false,
  })  : elements = [],
        _dashboardPosition = Offset.zero,
        dashboardSize = Size.zero,
        this.isDarkMode = isDarkMode,
        _backgroundParams = BackgroundParams(
            backgroundColor: config.getBackgroundColor(isDarkMode));

  /// The current elements in the dashboard
  List<NodeElement> elements;

  Offset _dashboardPosition;

  /// Dashboard size
  Size dashboardSize;

  /// Background parameters.
  BackgroundParams _backgroundParams;

  /// minimum zoom factor allowed
  /// default is 0.25
  /// setting it to 1 will prevent zooming out
  /// setting it to 0 will remove the limit
  double minimumZoomFactor = 0.3;

  double maximumZoomFactor = 1.2;

  MindMapConfig config;

  final List<ConnectionListener> _connectionListeners = [];

  bool isDarkMode = false;

  /// set the dark mode
  set darkMode(bool isDarkMode) {
    this.isDarkMode = isDarkMode;
    notifyListeners();
  }

  /// get the dark mode
  bool get darkMode => isDarkMode;

  /// add listener called when a new connection is created
  void addConnectionListener(ConnectionListener listener) {
    _connectionListeners.add(listener);
  }

  /// remove connection listener
  void removeConnectionListener(ConnectionListener listener) {
    _connectionListeners.remove(listener);
  }

  /// get the background parameters
  BackgroundParams get backgroundParams => _backgroundParams;

  /// set grid background parameters
  void setGridBackgroundParams(BackgroundParams params) {
    _backgroundParams = params;
    notifyListeners();
  }

  /// set [draggable] element property
  void setElementDraggable(
    NodeElement element,
    bool draggable, {
    bool notify = true,
  }) {
    element.isDraggable = draggable;
    if (notify) notifyListeners();
  }

  /// add a [NodeElement] to the dashboard
  /// Add a [NodeElement] to the dashboard with properly sized dimensions
  void _addElement(NodeElement element, {bool notify = true, int? position}) {
    // Use provided config or default values
    final cfg = config;

    // Assign a unique ID if needed
    if (element.id.isEmpty) {
      element.id = const Uuid().v4();
    }
    if (element.size == Size.zero) {
      final textStyle = element.textStyle;
      final textSpan = TextSpan(text: element.text, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        maxLines: 3,
        ellipsis: '...',
      )..layout(maxWidth: cfg.maxTextWidth);

      // Calculate appropriate dimensions with padding
      final horizontalPadding = cfg.nodePadding.horizontal;
      final verticalPadding = cfg.nodePadding.vertical;

      final width =
          math.max(100, textPainter.width + horizontalPadding).toDouble();
      final height =
          math.max(50, textPainter.height + verticalPadding).toDouble();

      // Update the element's size
      element.size = Size(width, height);
    }

    final theme = config.getTheme(isDarkMode);
    // Gán thuộc tính cho node dựa trên level
    element.backgroundColor = element.level < theme.levelColors.length
        ? theme.levelColors[element.level]
        : theme.defaultNodeColor;

    element.textStyle = theme.textStyle;
    element.border = theme.getBorderForLevel(element.level);
    element.borderRadius = theme.getBorderRadiusForLevel(element.level);
    element.shadowColor = theme.shadowColor;
    element.shadowBlurRadius = theme.shadowBlurRadius;

    // Set scale and add to elements list
    element.setScale(backgroundParams.scale, _backgroundParams.scale);
    elements.insert(position ?? elements.length, element);

    // if (notify) {
    //   notifyListeners();
    // }
  }

  /// find the element by its [id]
  int findElementIndexById(String id) {
    return elements.indexWhere((element) => element.id == id);
  }

  /// find the element by its [id] for convenience
  /// return null if not found
  NodeElement? findElementById(String id) {
    try {
      return elements.firstWhere((element) => element.id == id);
    } catch (e) {
      return null;
    }
  }

  /// find the connection from [srcElement] to [destElement]
  /// return null if not found.
  /// In case of multiple connections, first connection is returned.
  ConnectionParams? findConnectionByElements(
    NodeElement srcElement,
    NodeElement destElement,
  ) {
    try {
      return srcElement.next
          .firstWhere((element) => element.destElementId == destElement.id);
    } catch (e) {
      return null;
    }
  }

  /// find the source element of the [dest] element.
  NodeElement? findSrcElementByDestElement(NodeElement dest) {
    for (final element in elements) {
      for (final connection in element.next) {
        if (connection.destElementId == dest.id) {
          return element;
        }
      }
    }

    return null;
  }

  /// remove all elements
  void removeAllElements({bool notify = true}) {
    elements.clear();
    if (notify) notifyListeners();
  }

  /// remove the [handler] connection of [element]
  void removeElementConnection(
    NodeElement element, {
    bool notify = true,
  }) {
    var isSrc = false;
    for (final connection in element.next) {
      if (connection.arrowParams.startArrowPosition == Alignment.center) {
        isSrc = true;
        break;
      }
    }

    if (isSrc) {
      element.next.removeWhere(
        (handlerParam) =>
            handlerParam.arrowParams.startArrowPosition == Alignment.center,
      );
    } else {
      final src = findSrcElementByDestElement(element);
      if (src != null) {
        src.next.removeWhere(
          (handlerParam) => handlerParam.destElementId == element.id,
        );
      }
    }

    if (notify) notifyListeners();
  }

  /// remove the connection from [srcElement] to [destElement]
  void removeConnectionByElements(
    NodeElement srcElement,
    NodeElement destElement, {
    bool notify = true,
  }) {
    srcElement.next.removeWhere(
      (handlerParam) => handlerParam.destElementId == destElement.id,
    );
    if (notify) notifyListeners();
  }

  /// remove all the connection from the [element]
  void removeElementConnections(NodeElement element, {bool notify = true}) {
    element.next.clear();
    if (notify) notifyListeners();
  }

  /// remove all the elements with [id] from the dashboard
  void removeElementById(String id, {bool notify = true}) {
    // remove the element
    var elementId = '';
    elements.removeWhere((element) {
      if (element.id == id) {
        elementId = element.id;
      }
      return element.id == id;
    });

    // remove all connections to the elements found
    for (final e in elements) {
      e.next.removeWhere((handlerParams) {
        return elementId.contains(handlerParams.destElementId);
      });
    }
    if (notify) notifyListeners();
  }

  /// remove element
  /// return true if it has been removed
  bool removeElement(NodeElement element, {bool notify = true}) {
    // if the element is the root, ignore
    if (element.isRoot) return false;

    // Find all children first
    List<NodeElement> childrenToRemove = _findAllChildren(element);

    // Get this element's ID for connection removal
    final elementId = element.id;

    // Remove all children recursively (but don't notify on each removal)
    for (final child in childrenToRemove) {
      // Remove the child (without notification to avoid multiple refreshes)
      _removeElementWithoutChildren(child, notify: false);
    }

    // remove the element
    var found = false;

    elements.removeWhere((e) {
      if (e.id == element.id) found = true;
      return e.id == element.id;
    });

    // remove all connections to the element
    for (final e in elements) {
      e.next.removeWhere(
        (handlerParams) => handlerParams.destElementId == elementId,
      );
    }
    if (notify) notifyListeners();
    return found;
  }

  /// Helper method to remove an element without its children
  /// Used internally to avoid duplicate notifications
  bool _removeElementWithoutChildren(NodeElement element,
      {bool notify = true}) {
    var found = false;
    final elementId = element.id;

    elements.removeWhere((e) {
      if (e.id == element.id) found = true;
      return e.id == element.id;
    });

    // Remove all connections to the element
    for (final e in elements) {
      e.next.removeWhere(
        (handlerParams) => handlerParams.destElementId == elementId,
      );
    }

    if (notify) notifyListeners();
    return found;
  }

  /// Find all children and descendants of the given element
  List<NodeElement> _findAllChildren(NodeElement element) {
    List<NodeElement> result = [];
    List<String> idsToProcess = [];

    // Start with all direct children of the element
    for (final e in elements) {
      if (e.data.parentId == element.data.id) {
        result.add(e);
        idsToProcess.add(e.data.id);
      }
    }

    // Process all descendants using BFS
    int i = 0;
    while (i < idsToProcess.length) {
      String currentId = idsToProcess[i];

      // Find children of the current node
      for (final e in elements) {
        if (e.data.parentId == currentId) {
          result.add(e);
          idsToProcess.add(e.data.id);
        }
      }

      i++;
    }

    return result;
  }

  /// [factor] needs to be a non negative value.
  /// 1 is the default value.
  /// Giving a value above 1 will zoom the dashboard by the given factor
  /// and vice versa. Negative values will be ignored.
  /// [zoomFactor] will not go below [minimumZoomFactor]
  /// [focalPoint] is the point where the zoom is centered
  /// default is the center of the dashboard
  void setZoomFactor(double factor, {Offset? focalPoint}) {
    if (factor < minimumZoomFactor ||
        backgroundParams.scale == factor ||
        factor > maximumZoomFactor) {
      return;
    }

    focalPoint ??= Offset(dashboardSize.width / 2, dashboardSize.height / 2);

    for (final element in elements) {
      // applying new zoom
      element
        ..position =
            (element.position - focalPoint) / backgroundParams.scale * factor +
                focalPoint
        ..setScale(backgroundParams.scale, factor);
    }

    backgroundParams.setScale(factor, focalPoint);

    notifyListeners();
  }

  /// shorthand to get the current zoom factor
  double get zoomFactor {
    return backgroundParams.scale;
  }

  /// needed to know the diagram widget position to compute
  /// offsets for drag and drop elements
  void setDashboardPosition(Offset position) => _dashboardPosition = position;

  /// Get the position.
  Offset get position => _dashboardPosition;

  /// needed to know the diagram widget size
  void setDashboardSize(Size size) => dashboardSize = size;

  /// make an arrow connection from [sourceElement] to
  /// the elements with id [destId]
  /// [arrowParams] definition of arrow parameters
  void _addNextById(
    NodeElement sourceElement,
    String destId, {
    ArrowParams? arrowPrms,
  }) {
    final arrowParams = arrowPrms ??
        ArrowParams(color: sourceElement.backgroundColor, thickness: 6);

    /// Nếu `sourceElement` là root, bỏ qua
    if (sourceElement.isRoot) return;

    /// Nếu `sourceElement` đã có kết nối, không cho phép thêm kết nối mới
    if (sourceElement.next.isNotEmpty) {
      debugPrint(
          'Source element ${sourceElement.id} already has a connection. Cannot add another.');
      return;
    }

    var found = 0;
    arrowParams.setScale(backgroundParams.scale, _backgroundParams.scale);

    for (var i = 0; i < elements.length; i++) {
      if (elements[i].id == destId) {
        // Nếu `destId` đã tồn tại, thêm kết nối mới
        final conn = ConnectionParams(
          destElementId: elements[i].id,
          arrowParams: arrowParams,
        );
        sourceElement.next.add(conn);

        for (final listener in _connectionListeners) {
          listener(sourceElement, elements[i]);
        }

        found++;
      }
    }

    if (found == 0) {
      debugPrint('Element with $destId id not found!');
      return;
    }

    // if (notify) {
    //   notifyListeners();
    // }

    print(
        "Dashboard.addNextById: sourceElement.id: ${sourceElement.id}, destId: $destId, arrowParams: $arrowParams");
    print("Dashboard.addNextById: elements: $elements");
  }

  /// recenter the dashboard
  void recenter() {
    final center = Offset(dashboardSize.width / 2, dashboardSize.height / 2);
    _backgroundParams.offset = center;
    if (elements.isNotEmpty) {
      final currentDeviation = elements.first.position - center;
      for (final element in elements) {
        element.position -= currentDeviation;
      }
    }
    notifyListeners();
  }

  // /// move the dashboard by [offset]
  // void moveTo(Offset offset, Size size, {bool notify = true}) async {
  //   print(
  //     "[Dashboard] element position: $offset -- grid background position: ${_backgroundParams.offset}",
  //   );

  //   // Calculate the center of the viewport
  //   final viewportCenter = Offset(
  //     dashboardSize.width / 2,
  //     dashboardSize.height / 2,
  //   );

  //   // Calculate element's center in the current coordinate system
  //   final elementCenter = Offset(
  //     offset.dx + size.width / 2,
  //     offset.dy + size.height / 2,
  //   );

  //   // Calculate how much we need to move to center the element
  //   // This is the difference between where the element is and where we want it to be
  //   final requiredOffset = viewportCenter - elementCenter;

  //   // Move all elements by the calculated offset
  //   for (final el in elements) {
  //     el.position += requiredOffset;
  //   }

  //   // Move the grid background by the same offset
  //   _backgroundParams.offset += requiredOffset;

  //   if (notify) {
  //     // update the dashboard zoom
  //     // this.setZoomFactor(1.0);

  //     notifyListeners();
  //   }
  // }

  /// move to root element
  void moveToRootElement() {
    if (elements.isEmpty) return;
    // Find the root element
    final element = elements.firstWhere(
      (element) => element.isRoot,
      orElse: () => elements.first,
    );

    // Calculate the center of the viewport
    final viewportCenter = Offset(
      dashboardSize.width / 2,
      dashboardSize.height / 2,
    );

    // Calculate element's center in the current coordinate system
    final elementCenter = Offset(
      element.position.dx + element.size.width / 2,
      element.position.dy + element.size.height / 2,
    );

    // Calculate how much we need to move to center the element
    // This is the difference between where the element is and where we want it to be
    final requiredOffset = viewportCenter - elementCenter;

    // Move all elements by the calculated offset
    for (final el in elements) {
      el.position += requiredOffset;
    }

    // Move the grid background by the same offset
    _backgroundParams.offset += requiredOffset;

    notifyListeners();
  }

  late TreeGraph _graph;

  TreeGraph get graph => _graph;

  set graph(TreeGraph graph) {
    _graph = graph;
    notifyListeners();
  }

  /// Thêm một node con mới vào node cha
  /// [parentElement] là node cha
  /// [text] là text của node con (nếu không truyền sẽ dùng số thứ tự mặc định)
  /// [name] là tên của node con trong dữ liệu (nếu không truyền sẽ dùng text)
  /// [id] là id của node con (nếu không truyền sẽ tạo UUID mới)
  void addNewChildElement(
    NodeElement parentElement, {
    String? text,
    String? name,
    String? id,
    String? icon,
    String? description,
  }) {
    final rootNode = elements.firstWhere((e) => e.isRoot);

    // Tính toán vector hướng từ root đến parent
    final rootPos = rootNode.position +
        Offset(rootNode.size.width / 2, rootNode.size.height / 2);
    final parentPos = parentElement.position +
        Offset(parentElement.size.width / 2, parentElement.size.height / 2);
    final direction = parentPos - rootPos;

    // Xác định node cha nằm ở hướng nào so với root
    final isRight = direction.dx > 0;
    final isBelow = direction.dy > 0;

    // Khoảng cách cố định giữa node cha và node con
    const offsetDistance = 150.0;

    // Tìm tất cả node con hiện tại của parent
    final existingChildren =
        elements.where((e) => e.data.parentId == parentElement.id).toList();

    // Số lượng node con hiện tại
    final childCount = existingChildren.length;

    // Độ lệch tăng dần cho mỗi node con (30 pixel)
    const incrementalOffset = 30.0;

    // Tính toán vị trí cho node con dựa trên hướng của node cha
    Offset childOffset;

    if (direction.dx.abs() > direction.dy.abs()) {
      // Node cha nằm chủ yếu theo phương ngang (left/right)
      childOffset = Offset(
        isRight ? offsetDistance : -offsetDistance,
        childCount * incrementalOffset * (childCount % 2 == 0 ? 1 : -1),
      );
    } else {
      // Node cha nằm chủ yếu theo phương dọc (above/below)
      childOffset = Offset(
        childCount * incrementalOffset * (childCount % 2 == 0 ? 1 : -1),
        isBelow ? offsetDistance : -offsetDistance,
      );
    }

    // Vị trí cuối cùng của node con
    final childPosition = parentElement.position + childOffset;

    // Tạo node mới
    final nodeId = id ?? const Uuid().v4();
    final nodeText = text ?? '${elements.length}';
    final nodeName = name ?? nodeText;

    final newElement = NodeElement(
      position: childPosition,
      text: nodeText,
      data: MindMapNode(id: nodeId, name: nodeName, parentId: parentElement.id),
      textStyle: config.getTextStyle(isDarkMode),
      level: parentElement.level + 1,
      description: description ?? "",
      icon: icon ?? "",
    );

    // Thêm element mới và tạo kết nối
    _addElement(newElement);
    _addNextById(newElement, parentElement.id);

    notifyListeners();
  }

  void setConfig(MindMapConfig config) {
    this.config = config;
    notifyListeners();
  }

  /// Tạo bố cục cho mind map từ dữ liệu và cấu hình cho trước
  void layoutMindMap(MindMapData data, MindMapConfig config,
      {bool preservePositions = false}) {
    // Xóa tất cả elements hiện tại khi không phải là update
    if (!preservePositions) {
      elements.clear();
    }

    // Tạo đồ thị từ dữ liệu
    final (graph, edges) = _buildGraph(data);

    this.graph = graph;

    // Áp dụng thuật toán bố trí cây
    _applyTreeLayout(config, data);

    // Tính toán cấp độ các node để gán màu
    final nodeLevels = _calculateNodeLevels(data);

    // Tạo NodeElements từ layout đã tính toán
    final nodeMap = _createElementsFromLayout(
      graph,
      nodeLevels,
      data,
      config,
      preservePositions,
    );

    // Tạo connections giữa các nodes
    _createConnections(data, nodeMap);

    _applyTreeLayout(config, data);

    notifyListeners();
  }

  /// Khởi tạo mind map từ dữ liệu mới
  void init(MindMapData data, Size size) {
    this.dashboardSize = size;
    layoutMindMap(data, config, preservePositions: false);
  }

  /// Cập nhật bố cục của mind map với cấu hình mới
  void updateTreeLayout(MindMapConfig newConfig,
      {bool preservePositions = false}) {
    final currentData = _createDataFromElements();
    setConfig(newConfig);
    layoutMindMap(currentData, newConfig, preservePositions: preservePositions);
  }

  /// Tạo MindMapData từ elements hiện tại
  MindMapData _createDataFromElements() {
    final nodes = <MindMapNode>[];
    final edges = <MindMapEdge>[];

    for (final element in elements) {
      nodes.add(
        MindMapNode(
          id: element.data.id,
          name: element.data.name,
          parentId: element.data.parentId,
        ),
      );

      for (final connection in element.next) {
        edges.add(MindMapEdge(
          sourceId: element.id,
          destinationId: connection.destElementId,
        ));
      }
    }

    return MindMapData(nodes: nodes, edges: edges);
  }

  /// Xây dựng đồ thị từ dữ liệu
  (TreeGraph, List<MindMapEdge>) _buildGraph(MindMapData data) {
    final graph = TreeGraph();

    // Thêm nodes vào đồ thị
    for (final node in data.nodes) {
      graph.addNode(TreeNode(node.id)..size = minSize);
    }

    // Thêm edges vào đồ thị
    for (final edge in data.edges) {
      final sourceNode = graph.getNodeUsingId(edge.destinationId);
      final destNode = graph.getNodeUsingId(edge.sourceId);
      graph.addEdge(sourceNode, destNode);
    }

    return (graph, data.edges);
  }

  /// Áp dụng thuật toán bố trí cây
  void _applyTreeLayout(MindMapConfig config, MindMapData data) {
    // Tính toán khoảng cách giữa các node cùng cấp
    double sibSeparation = _calculateSiblingSeparation(
      data,
      separationFactor: config.siblingSeparationFactor,
      maxTextWidth: config.maxTextWidth,
      textStyle: config.getTextStyle(isDarkMode),
    );

    // Cấu hình thuật toán bố trí
    TreeLayoutConfiguration builder = TreeLayoutConfiguration()
      ..orientation = config.orientation
      ..levelSeparation = config.levelSeparation
      ..siblingSeparation = sibSeparation.toInt()
      ..subtreeSeparation =
          (sibSeparation * config.subtreeSeparationFactor).toInt();

    // Chạy thuật toán
    final algo = TreeLayoutAlgorithm(builder);
    algo.run(graph, 100, 100);
  }

  /// Tạo NodeElements từ layout đã tính toán
  Map<String, NodeElement> _createElementsFromLayout(
      TreeGraph graph,
      Map<String, int> nodeLevels,
      MindMapData data,
      MindMapConfig config,
      bool preservePositions) {
    final nodeMap = <String, NodeElement>{};
    final existingNodes = <String, NodeElement>{};

    // Nếu giữ lại vị trí, lưu trữ các node hiện tại
    if (preservePositions) {
      for (final element in elements) {
        existingNodes[element.id] = element;
      }
      elements.clear();
    }

    for (final node in data.nodes) {
      final graphNode = graph.getNodeUsingId(node.id);

      // Tính toán kích thước dựa trên nội dung
      final textSpan =
          TextSpan(text: node.name, style: config.getTextStyle(isDarkMode));
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
        maxLines: 3,
      )..layout(maxWidth: config.maxTextWidth);

      final horizontalPadding = config.nodePadding.horizontal;
      final verticalPadding = config.nodePadding.vertical;

      final width =
          (math.max(100, textPainter.width + horizontalPadding)).toDouble();
      final height =
          (math.max(50, textPainter.height + verticalPadding)).toDouble();

      // Cập nhật kích thước của node trong đồ thị
      graphNode.size = Size(width, height);

      // Lấy cấp độ node để gán màu
      final level = nodeLevels[node.id] ?? 0;

      // Xác định vị trí node
      Offset position;
      if (preservePositions && existingNodes.containsKey(node.id)) {
        // Giữ lại vị trí hiện tại nếu được yêu cầu
        position = existingNodes[node.id]!.position;
      } else if (node.position != null) {
        // Sử dụng vị trí từ dữ liệu nếu có
        position = Offset(node.position!.x, node.position!.y);
      } else {
        // Sử dụng vị trí tính toán từ thuật toán
        position = Offset(
          graphNode.position.dx + width / 2,
          graphNode.position.dy + height / 2,
        );
      }

      // Tạo NodeElement với vị trí và kích thước
      final nodeElement = NodeElement(
        data: node,
        position: position,
        size: Size(width, height),
        text: node.name,
        textStyle: config.getTextStyle(isDarkMode),
        textSize: config.getTextStyle(isDarkMode).fontSize ?? 16,
        isRoot: node.parentId == null,
        level: level,
      );

      // Lưu trữ NodeElement
      nodeMap[node.id] = nodeElement;
      _addElement(nodeElement, notify: false);
    }

    return nodeMap;
  }

  /// Tạo connections giữa các nodes
  void _createConnections(MindMapData data, Map<String, NodeElement> nodeMap) {
    for (final edge in data.edges) {
      final sourceElement = nodeMap[edge.sourceId];
      final destElement = nodeMap[edge.destinationId];

      if (sourceElement != null && destElement != null) {
        sourceElement.next.add(
          ConnectionParams(
            arrowParams: ArrowParams(
              color: sourceElement.backgroundColor,
            ),
            destElementId: destElement.id,
          ),
        );
      }
    }
  }

  void updateTheme(bool isDarkMode) {
    this.isDarkMode = isDarkMode;

    final theme = config.getTheme(isDarkMode);

    /// Update các thuộc tính cho tất cả elements
    for (final element in elements) {
      element.setStyleFromTheme(theme);
    }

    // Cập nhật màu nền
    backgroundParams.backgroundColor = theme.backgroundColor;

    notifyListeners();

    /// Update the theme of the mind map
    /// Background color
    /// Node color
    /// Text color
    /// Arrow color
  }

  /// save the current state of the dashboard
  /// to a [MindMapData] object
  MindMapData save() {
    final nodes = <MindMapNode>[];
    final edges = <MindMapEdge>[];

    final currentZoom = backgroundParams.scale;

    for (final element in elements) {
      // Nếu zoom factor hiện tại khác 1.0, cần chuẩn hóa vị trí
      final normalizedPosition = currentZoom != 1.0
          ? _normalizePositionToScale1(element.position, currentZoom)
          : element.position;

      nodes.add(
        MindMapNode(
          id: element.data.id,
          name: element.data.name,
          parentId: element.data.parentId,
          position: MindMapNodePosition(
            level: element.level,
            x: normalizedPosition.dx,
            y: normalizedPosition.dy,
          ),
          order: element.order,
          description: element.description,
        ),
      );
      for (final connection in element.next) {
        edges.add(MindMapEdge(
          sourceId: element.id,
          destinationId: connection.destElementId,
        ));
      }
    }

    return MindMapData(nodes: nodes, edges: edges);
  }

  /// Chuyển đổi tọa độ từ hệ zoom hiện tại về hệ zoom=1.0
  Offset _normalizePositionToScale1(Offset position, double currentZoom) {
    // Để chuẩn hóa về zoom 1.0, chia vị trí cho hệ số zoom hiện tại
    final viewportCenter = Offset(
      dashboardSize.width / 2,
      dashboardSize.height / 2,
    );

    // Tính toán vị trí tương đối so với trung tâm
    final relativeToCenter = position - viewportCenter;

    // Chuẩn hóa khoảng cách tương đối về zoom 1.0
    final normalizedRelative = (relativeToCenter / currentZoom);

    // Chuyển lại về tọa độ tuyệt đối
    return viewportCenter + normalizedRelative;
  }

  void changeOrientation(
    TreeLayoutOrientation newOrientation, {
    int? levelSeparation,
    double? siblingSeparationFactor,
    double? subtreeSeparationFactor,
  }) {
    if (config.orientation == newOrientation) {
      return; // Không thay đổi nếu orientation không thay đổi
    }
    // Tạo config mới với orientation mới
    final newConfig = MindMapConfig(
      orientation: newOrientation,
      // Giữ nguyên các thuộc tính khác từ config hiện tại
      levelSeparation: levelSeparation ?? config.levelSeparation,
      siblingSeparationFactor:
          siblingSeparationFactor ?? config.siblingSeparationFactor,
      subtreeSeparationFactor:
          subtreeSeparationFactor ?? config.subtreeSeparationFactor,
    );

    // Cập nhật bố cục với cấu hình mới
    updateTreeLayout(newConfig, preservePositions: false);

    // Di chuyển về root node sau khi thay đổi layout
    moveToRootElement();
  }

  void dispose() {
    // clear all elements
    elements.clear();
    // clear all connections
    for (final element in elements) {
      element.next.clear();
    }
    // clear all listeners
    _connectionListeners.clear();

    super.dispose();
  }
}

// Update the calculateSiblingSeparation method to use configuration parameters
double _calculateSiblingSeparation(
  MindMapData mindMapData, {
  required TextStyle textStyle,
  double separationFactor = 1.2,
  double maxTextWidth = 150.0,
  EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
}) {
  // Find the maximum node width
  double maxWidth = 100.0; // Default value

  for (final node in mindMapData.nodes) {
    final textSpan = TextSpan(text: node.name, style: textStyle);
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      maxLines: 3,
      ellipsis: '...',
    )..layout(maxWidth: maxTextWidth);

    final width =
        (math.max(100, textPainter.width + padding.horizontal)).toDouble();
    if (width > maxWidth) maxWidth = width;
  }

  // Calculate minimum distance as the specified factor times the maximum width
  return maxWidth * separationFactor;
}

// Calculate level for each node using BFS
Map<String, int> _calculateNodeLevels(MindMapData mindMapData) {
  Map<String, int> levels = {};

  // Find root node
  final rootNode = mindMapData.nodes.firstWhere((node) => node.parentId == null,
      orElse: () => mindMapData.nodes.first);

  // Mark root as level 0
  levels[rootNode.id] = 0;

  // Queue for BFS traversal
  List<String> queue = [rootNode.id];

  // Map to store children of each node
  Map<String, List<String>> childrenMap = {};
  for (final edge in mindMapData.edges) {
    if (!childrenMap.containsKey(edge.destinationId)) {
      childrenMap[edge.destinationId] = [];
    }
    childrenMap[edge.destinationId]!.add(edge.sourceId);
  }

  // BFS to determine levels
  while (queue.isNotEmpty) {
    final nodeId = queue.removeAt(0);
    final currentLevel = levels[nodeId]!;

    // Process all children
    if (childrenMap.containsKey(nodeId)) {
      for (final childId in childrenMap[nodeId]!) {
        levels[childId] = currentLevel + 1;
        queue.add(childId);
      }
    }
  }

  return levels;
}
