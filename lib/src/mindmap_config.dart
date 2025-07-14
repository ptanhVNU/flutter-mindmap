import 'package:flutter/cupertino.dart';

import 'package:flutter_mind_map/flutter_mind_map.dart';

const minSize = Size(100, 80);

const maxTextLine = 4;

/// [MindMapConfig] is a configuration class for customizing the appearance and behavior of a mind map.
/// It allows you to set various properties such as orientation, text style,
/// default node color, maximum text width, level separation, sibling separation factor,
/// subtree separation factor, level colors, and node padding.
class MindMapConfig {
  /// Hướng bố trí của cây
  final TreeLayoutOrientation orientation;

  /// Theme cho light mode
  final MindMapTheme lightTheme;

  /// Theme cho dark mode
  final MindMapTheme darkTheme;

  /// Chiều rộng tối đa của text trong node
  final double maxTextWidth;

  /// Khoảng cách dọc giữa các cấp
  final int levelSeparation;

  /// Hệ số nhân cho khoảng cách giữa các node con
  final double siblingSeparationFactor;

  /// Hệ số nhân cho khoảng cách giữa các nhánh con
  final double subtreeSeparationFactor;

  /// Padding xung quanh text trong node
  final EdgeInsets nodePadding;

  const MindMapConfig({
    this.orientation = TreeLayoutOrientation.centerOutward,
    MindMapTheme? lightTheme,
    MindMapTheme? darkTheme,
    this.maxTextWidth = 200,
    this.levelSeparation = 100,
    this.siblingSeparationFactor = 1.5,
    this.subtreeSeparationFactor = 1.2,
    this.nodePadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
  })  : lightTheme = lightTheme ?? MindMapTheme.light,
        darkTheme = darkTheme ?? MindMapTheme.dark;

  /// Lấy theme dựa theo darkMode flag
  MindMapTheme getTheme(bool isDarkMode) {
    return isDarkMode ? darkTheme : lightTheme;
  }

  /// Lấy các màu cấp độ dựa vào theme
  List<Color> getLevelColors(bool isDarkMode) {
    return getTheme(isDarkMode).levelColors;
  }

  /// Lấy màu mặc định cho node
  Color getDefaultNodeColor(bool isDarkMode) {
    return getTheme(isDarkMode).defaultNodeColor;
  }

  /// Lấy màu nền dựa vào theme
  Color getBackgroundColor(bool isDarkMode) {
    return getTheme(isDarkMode).backgroundColor;
  }

  /// Lấy TextStyle dựa vào theme
  TextStyle getTextStyle(bool isDarkMode) {
    return getTheme(isDarkMode).textStyle;
  }

  /// Lấy border cho level
  BorderSide getLevelBorder(bool isDarkMode, int level) {
    final theme = getTheme(isDarkMode);
    return theme.getBorderForLevel(level);
  }

  /// Lấy border radius cho level
  BorderRadius getLevelBorderRadius(bool isDarkMode, int level) {
    final theme = getTheme(isDarkMode);
    return theme.getBorderRadiusForLevel(level);
  }

  /// Tạo bản sao với các giá trị mới
  MindMapConfig copyWith({
    TreeLayoutOrientation? orientation,
    MindMapTheme? lightTheme,
    MindMapTheme? darkTheme,
    double? maxTextWidth,
    int? levelSeparation,
    double? siblingSeparationFactor,
    double? subtreeSeparationFactor,
    EdgeInsets? nodePadding,
  }) {
    return MindMapConfig(
      orientation: orientation ?? this.orientation,
      lightTheme: lightTheme ?? this.lightTheme,
      darkTheme: darkTheme ?? this.darkTheme,
      maxTextWidth: maxTextWidth ?? this.maxTextWidth,
      levelSeparation: levelSeparation ?? this.levelSeparation,
      siblingSeparationFactor:
          siblingSeparationFactor ?? this.siblingSeparationFactor,
      subtreeSeparationFactor:
          subtreeSeparationFactor ?? this.subtreeSeparationFactor,
      nodePadding: nodePadding ?? this.nodePadding,
    );
  }

  @override
  bool operator ==(covariant MindMapConfig other) {
    if (identical(this, other)) return true;

    return other.orientation == orientation &&
        other.lightTheme == lightTheme &&
        other.darkTheme == darkTheme &&
        other.maxTextWidth == maxTextWidth &&
        other.levelSeparation == levelSeparation &&
        other.siblingSeparationFactor == siblingSeparationFactor &&
        other.subtreeSeparationFactor == subtreeSeparationFactor &&
        other.nodePadding == nodePadding;
  }

  @override
  int get hashCode {
    return orientation.hashCode ^
        lightTheme.hashCode ^
        darkTheme.hashCode ^
        maxTextWidth.hashCode ^
        levelSeparation.hashCode ^
        siblingSeparationFactor.hashCode ^
        subtreeSeparationFactor.hashCode ^
        nodePadding.hashCode;
  }
}
