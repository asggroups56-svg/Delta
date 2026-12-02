import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class TreeScrollPagination {
  final GlobalKey anchorKey = GlobalKey();
  ScrollPosition? _position;

  void attach(BuildContext context, VoidCallback onScroll) {
    final position = Scrollable.maybeOf(context)?.position;
    if (identical(position, _position)) return;

    _position?.removeListener(onScroll);
    _position = position;
    _position?.addListener(onScroll);
  }

  void detach(VoidCallback onScroll) {
    _position?.removeListener(onScroll);
    _position = null;
  }

  bool get isNearViewportEnd {
    final position = _position;
    final renderObject = anchorKey.currentContext?.findRenderObject();
    if (position == null ||
        position.viewportDimension <= 0 ||
        renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize) {
      return false;
    }

    final viewport = RenderAbstractViewport.maybeOf(renderObject);
    if (viewport == null || viewport is! RenderBox) return false;

    final topOffset = viewport
        .getOffsetToReveal(renderObject, 0, axis: Axis.vertical)
        .offset;
    final bottomRevealOffset = viewport
        .getOffsetToReveal(renderObject, 1, axis: Axis.vertical)
        .offset;
    final viewportStart = position.pixels;
    final viewportEnd = viewportStart + position.viewportDimension;
    final objectBottom = bottomRevealOffset + position.viewportDimension;
    final isVisible = viewportStart <= objectBottom && viewportEnd >= topOffset;
    final threshold = position.viewportDimension * 0.25;

    return isVisible && viewportStart >= bottomRevealOffset - threshold;
  }
}
