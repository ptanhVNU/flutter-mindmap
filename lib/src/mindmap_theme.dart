import 'package:flutter/material.dart';

/// MindMapTheme quản lý các màu sắc và style cho Mind Map
class MindMapTheme {
  /// Màu cho các cấp độ node khác nhau
  final List<Color> levelColors;

  /// Border style cho từng level
  final List<BorderSide> levelBorders;

  /// Border radius cho từng level
  final List<BorderRadius> levelBorderRadiuses;

  /// Màu mặc định cho các node không thuộc level nào trong levelColors
  final Color defaultNodeColor;

  /// Border mặc định cho các node không thuộc level nào
  final BorderSide defaultBorder;

  /// Border radius mặc định
  final BorderRadius defaultBorderRadius;

  /// Màu nền của Mind Map
  final Color backgroundColor;

  /// TextStyle cho các node
  final TextStyle textStyle;

  /// Màu của shadow
  final Color shadowColor;

  /// Độ mờ của shadow
  final double shadowBlurRadius;

  /// Theme mặc định cho Light mode
  static const MindMapTheme light = MindMapTheme(
    levelColors: [
      Color(0xFFB5D0FF), // Soft Blue
      Color(0xFFC9F4C7), // Mint Green
      Color(0xFFFFF3B0), // Light Yellow
      Color(0xFFFFD6D6), // Soft Pink
      Color(0xFFE3D7FF), // Lavender
      Color(0xFFCDF0EA), // Pale Cyan
      Color(0xFFFFE0B5), // Pastel Orange
      Color(0xFFD0EBFF), // Light Sky Blue
      Color(0xFFFAE1DD), // Blush
    ],
    levelBorders: [
      BorderSide(color: Colors.black26, width: 1.5), // Root - thicker border
    ],
    levelBorderRadiuses: [
      BorderRadius.all(Radius.circular(12)), // Root
      BorderRadius.all(Radius.circular(8)), // Level 1
      BorderRadius.all(Radius.circular(8)), // Level 2
      BorderRadius.all(Radius.circular(8)), // Level 3
      BorderRadius.all(Radius.circular(8)), // Level 4
      BorderRadius.all(Radius.circular(8)), // Level 5
      BorderRadius.all(Radius.circular(8)), // Level 6
    ],
    defaultNodeColor: Color(0xFF607D8B),
    defaultBorder: BorderSide.none,
    defaultBorderRadius: BorderRadius.all(Radius.circular(8)),
    backgroundColor: Color(0xFFF5F5F5),
    textStyle: TextStyle(
      fontSize: 16,
      color: Color(0xFF000000),
      fontWeight: FontWeight.w400,
    ),
    shadowColor: Colors.black26,
    shadowBlurRadius: 3.0,
  );

  /// Theme mặc định cho Dark mode
  static const MindMapTheme dark = MindMapTheme(
    levelColors: [
      Color(0xFF6C9BCF), // Muted Blue
      Color(0xFF88BDBC), // Soft Teal
      Color(0xFFEFD9A7), // Faded Yellow
      Color(0xFFE7A9A9), // Soft Red
      Color(0xFFCBAACB), // Dusty Lavender
      Color(0xFF97D2FB), // Gentle Sky
      Color(0xFFF7C59F), // Warm Sand
      Color(0xFFA4C3B2), // Pale Sage
      Color(0xFFD5AAFF), // Soft Purple
    ],
    levelBorders: [
      BorderSide(color: Colors.white30, width: 1.5), // Root - thicker border
      BorderSide(color: Colors.white24, width: 1.0), // Level 1
      BorderSide(color: Colors.white24, width: 1.0), // Level 2
      BorderSide(color: Colors.white24, width: 1.0), // Level 3
      BorderSide(color: Colors.white24, width: 1.0), // Level 4
      BorderSide(color: Colors.white24, width: 1.0), // Level 5
      BorderSide(color: Colors.white24, width: 1.0), // Level 6
    ],
    levelBorderRadiuses: [
      BorderRadius.all(Radius.circular(12)), // Root
      BorderRadius.all(Radius.circular(8)), // Level 1
      BorderRadius.all(Radius.circular(8)), // Level 2
      BorderRadius.all(Radius.circular(8)), // Level 3
      BorderRadius.all(Radius.circular(8)), // Level 4
      BorderRadius.all(Radius.circular(8)), // Level 5
      BorderRadius.all(Radius.circular(8)), // Level 6
    ],
    defaultNodeColor: Color(0xFF90A4AE),
    defaultBorder: BorderSide(color: Colors.white24, width: 1.0),
    defaultBorderRadius: BorderRadius.all(Radius.circular(8)),
    backgroundColor: Color(0xFF212121),
    textStyle: TextStyle(
      fontSize: 16,
      color: Color(0xFFFFFFFF),
      fontWeight: FontWeight.w400,
    ),
    shadowColor: Colors.black54,
    shadowBlurRadius: 4.0,
  );

  /// Constructor cho phép định nghĩa tùy chỉnh các thuộc tính
  const MindMapTheme({
    required this.levelColors,
    required this.levelBorders,
    required this.levelBorderRadiuses,
    required this.defaultNodeColor,
    required this.defaultBorder,
    required this.defaultBorderRadius,
    required this.backgroundColor,
    required this.textStyle,
    required this.shadowColor,
    this.shadowBlurRadius = 3.0,
  });

  /// Tạo một theme tùy chỉnh từ theme mặc định
  MindMapTheme copyWith({
    List<Color>? levelColors,
    List<BorderSide>? levelBorders,
    List<BorderRadius>? levelBorderRadiuses,
    Color? defaultNodeColor,
    BorderSide? defaultBorder,
    BorderRadius? defaultBorderRadius,
    Color? backgroundColor,
    TextStyle? textStyle,
    Color? shadowColor,
    double? shadowBlurRadius,
  }) {
    return MindMapTheme(
      levelColors: levelColors ?? this.levelColors,
      levelBorders: levelBorders ?? this.levelBorders,
      levelBorderRadiuses: levelBorderRadiuses ?? this.levelBorderRadiuses,
      defaultNodeColor: defaultNodeColor ?? this.defaultNodeColor,
      defaultBorder: defaultBorder ?? this.defaultBorder,
      defaultBorderRadius: defaultBorderRadius ?? this.defaultBorderRadius,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textStyle: textStyle ?? this.textStyle,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlurRadius: shadowBlurRadius ?? this.shadowBlurRadius,
    );
  }

  /// Lấy border radius cho một level cụ thể
  BorderRadius getBorderRadiusForLevel(int level) {
    if (level < levelBorderRadiuses.length) {
      return levelBorderRadiuses[level];
    }
    return defaultBorderRadius;
  }

  /// Lấy border cho một level cụ thể
  BorderSide getBorderForLevel(int level) {
    if (level < levelBorders.length) {
      return levelBorders[level];
    }
    return defaultBorder;
  }
}
