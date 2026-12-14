import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// How a screen is written onto the wall: it fades in as it rises 24 px into
/// place over the tokens' standard time, on the enter curve; it leaves the
/// same way down on the exit curve. With reduce motion it comes and goes at
/// once.
class ClayRoute<T> extends PageRouteBuilder<T> {
  ClayRoute(
    BuildContext context, {
    required WidgetBuilder builder,
    RouteSettings? settings,
  }) : this._(
         context.tokens,
         context.tokens.motion(context, context.tokens.standard),
         builder,
         settings,
       );

  ClayRoute._(
    this._tokens,
    Duration duration,
    WidgetBuilder builder,
    RouteSettings? settings,
  ) : super(
        settings: settings,
        transitionDuration: duration,
        reverseTransitionDuration: duration,
        pageBuilder: (context, _, _) => builder(context),
      );

  final MizanTokens _tokens;

  /// Made once, on the route's own animation, and disposed with the route.
  CurvedAnimation? _curve;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final a = _curve ??= CurvedAnimation(
      parent: animation,
      curve: _tokens.enter,
      // Played backwards on the way out, so flipped: in time, the exit curve.
      reverseCurve: _tokens.exit.flipped,
    );
    // Vertical, so it reads the same in either direction.
    return AnimatedBuilder(
      animation: a,
      child: FadeTransition(opacity: a, child: child),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 24 * (1 - a.value)),
        child: child,
      ),
    );
  }

  @override
  void dispose() {
    _curve?.dispose();
    super.dispose();
  }
}
