import 'package:flutter/material.dart';
import 'package:flutter_mind_map/flutter_mind_map.dart';

/// Common widget for the element text
class ElementTextWidget extends StatelessWidget {
  ///
  const ElementTextWidget({
    required this.element,
    super.key,
  });

  ///
  final NodeElement element;

  @override
  Widget build(BuildContext context) {
    final textStyle = element.textStyle.copyWith(
      fontSize: element.textSize,
      color: element.backgroundColor.computeLuminance() > 0.5
          ? Colors.black
          : Colors.white,
    );

    return Center(
      child: Text(
        element.text,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: textStyle,
      ),
    );
  }
}
