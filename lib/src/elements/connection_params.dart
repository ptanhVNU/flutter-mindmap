import 'package:flutter_mind_map/src/ui/draw_arrow.dart';

/// Connection parameters.
class ConnectionParams {
  ///
  ConnectionParams({
    required this.destElementId,
    required this.arrowParams,
  });

  /// Unique element ID where this connection points.
  final String destElementId;

  /// Arrow parameters.
  final ArrowParams arrowParams;

  @override
  String toString() {
    return 'ConnectionParams{destElementId: $destElementId, arrowParams: $arrowParams}';
  }
}
