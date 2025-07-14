import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

/// Kinf od element
enum ElementKind {
  ///
  rectangle,

  ///
  diamond,

  ///
  oval,

  ///
  parallelogram,

  ///
  hexagon,
}

/// Class to store [NodeElement]s and notify its changes
/// with root node element next connections is null and is not resizable, is not draggable and is not deletable
/// always is connectable, locate in the center of the dashboard
class NodeElement extends ChangeNotifier {
  ///
  NodeElement({
    required this.data,
    required this.textStyle,
    Offset position = Offset.zero,
    this.size = Size.zero,
    this.text = '',
    this.icon = '🤥',
    this.backgroundColor = Colors.white,
    List<ConnectionParams>? next,
    this.iconSize = 30,
    this.textSize = 16,
    bool isRoot = false,
    this.level = 0,
    this.border,
    this.borderRadius,
    this.shadowColor = Colors.black26,
    this.shadowBlurRadius = 3.0,
    this.shadowOffset = const Offset(0, 2),
    this.description = '',
    this.order = -1,
  })  : next = next ?? [],
        id = data.id,
        isRoot = isRoot,
        isDraggable = !isRoot,
        isDeletable = !isRoot,
        // fixing offset issue under extreme scaling
        this.position = position -
            Offset(
              size.width / 2,
              size.height / 2,
            );

  /// Background color of the element
  Color backgroundColor;

  /// Kind-specific data
  final MindMapNode data;

  /// Unique id set when adding a [NodeElement] with [Dashboard.addElement()]
  String id;

  /// Whether this element can be deleted quickly by clicking on the trash icon
  bool isDeletable;

  /// Whether this element can be dragged around
  bool isDraggable;

  /// List of connections from this element
  List<ConnectionParams> next;

  /// The position of the [NodeElement]
  Offset position;

  /// The size of the [NodeElement]
  Size size;

  /// Element text
  String text;

  /// Whether this element is the root of the tree
  bool isRoot = false;

  /// The size of element icon
  double iconSize;

  /// style of the text in the element
  TextStyle textStyle;

  double textSize = 14;

  String icon;

  int level = 0;

  /// Border của node
  BorderSide? border;

  /// Border radius của node
  BorderRadius? borderRadius;

  /// Màu của shadow
  Color shadowColor;

  /// Độ mờ của shadow
  double shadowBlurRadius;

  /// Vị trí của shadow
  Offset shadowOffset;

  String description = '';

  // order để duyệt các node, chỉ cho các node cấp 0,1
  int order;

  @override
  bool operator ==(covariant NodeElement other) {
    if (identical(this, other)) return true;

    return other.id == id;
  }

  @override
  int get hashCode {
    return position.hashCode ^
        size.hashCode ^
        text.hashCode ^
        id.hashCode ^
        backgroundColor.hashCode ^
        next.hashCode ^
        isDeletable.hashCode;
  }

  @override
  String toString() {
    return 'FlowElement text: $text, next: $next}';
  }

  // Get the handler center of this handler for the given alignment.
  Offset getHandlerPosition(Alignment alignment) {
    // The zero position coordinate is the top-left of this element.
    final ret = Offset(
      position.dx + (size.width * ((alignment.x + 1) / 2)) + iconSize / 2,
      position.dy + (size.height * ((alignment.y + 1) / 2) + iconSize / 2),
    );
    return ret;
  }

  /// Sets a new scale
  void setScale(double currentZoom, double factor) {
    // scale = factor / currentZoom;
    size = size / currentZoom * factor;
    textSize = textSize / currentZoom * factor;
    iconSize = iconSize / currentZoom * factor;
    for (final element in next) {
      element.arrowParams.setScale(currentZoom, factor);
    }

    // notifyListeners();
  }

  /// Used internally to set an unique Uuid to this element
  void setId(String id) => this.id = id;

  /// Set text
  void setText(String text) {
    this.text = text;
    notifyListeners();
  }

  /// Set background color
  void setBackgroundColor(Color color) {
    backgroundColor = color;
    notifyListeners();
  }

  /// Set border
  void setBorder(BorderSide border) {
    this.border = border;
    notifyListeners();
  }

  /// Set border radius
  void setBorderRadius(BorderRadius borderRadius) {
    this.borderRadius = borderRadius;
    notifyListeners();
  }

  /// Set node style từ theme
  void setStyleFromTheme(MindMapTheme theme) {
    backgroundColor = level < theme.levelColors.length
        ? theme.levelColors[level]
        : theme.defaultNodeColor;

    border = theme.getBorderForLevel(level);
    borderRadius = theme.getBorderRadiusForLevel(level);
    textStyle = theme.textStyle;

    shadowColor = theme.shadowColor;
    shadowBlurRadius = theme.shadowBlurRadius;

    notifyListeners();
  }

  /// Change element position in the dashboard
  void changePosition(Offset newPosition) {
    position = newPosition;
    notifyListeners();
  }

  /// Change element size
  void changeSize(Size newSize) {
    size = newSize;
    if (size.width < 40) size = Size(40, size.height);
    if (size.height < 40) size = Size(size.width, 40);
    notifyListeners();
  }

  void setIcon(String icon) {
    this.icon = icon;
    notifyListeners();
  }

  void setDescription(String description) {
    this.description = description;
    notifyListeners();
  }
}
