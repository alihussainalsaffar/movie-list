import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Animated overscroll that follows the platform: the list stretches on
/// Android, Windows and the web, and bounces on iOS and macOS.
///
/// Lists can always be pulled, even when they are shorter than the screen,
/// and a mouse can drag them too, so the effect shows on a computer.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  bool _bounces(BuildContext context) {
    final platform = getPlatform(context);
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => _bounces(context)
      ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
      : const ClampingScrollPhysics(parent: AlwaysScrollableScrollPhysics());

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    if (_bounces(context)) return child;
    return StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    );
  }

  /// Each page adds its own scrollbar, so none is added here.
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}
