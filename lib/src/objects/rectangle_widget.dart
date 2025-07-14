import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';
import 'package:flutter_mind_map/src/objects/element_text_widget.dart';

/// A kind of element
class RectangleWidget extends StatelessWidget {
  ///
  const RectangleWidget({
    required this.element,
    super.key,
  });

  ///
  final NodeElement element;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: element.size.width,
      height: element.size.height,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: element.borderRadius,
              color: element.backgroundColor,
              border: element.border != null
                  ? Border.fromBorderSide(element.border!)
                  : null,
              boxShadow: [
                BoxShadow(
                  color: element.shadowColor,
                  offset: element.shadowOffset,
                  blurRadius: element.shadowBlurRadius,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: ElementTextWidget(element: element),
          ),
        ],
      ),
    );
  }
}
