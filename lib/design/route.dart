import 'package:flutter/widgets.dart';

import 'tokens.dart';

/// How a screen is written onto the wall: it fades in as it rises 24 px into
/// place, over the tokens' standard time; it leaves the same way down. With
/// reduce motion it only crossfades.
class ClayRoute<T> extends PageRouteBuilder<T> {
  ClayRoute({
    required MizanTokens tokens,
    required WidgetBuilder builder,
    super.settings,
  }) : super(
         transitionDuration: tokens.standard,
         reverseTransitionDuration: tokens.standard,
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, animation, _, child) {
           final a = CurvedAnimation(
             parent: animation,
             curve: tokens.enter,
             reverseCurve: tokens.exit,
           );
           final fade = FadeTransition(opacity: a, child: child);
           if (MediaQuery.disableAnimationsOf(context)) return fade;
           // Vertical, so it reads the same in either direction.
           return AnimatedBuilder(
             animation: a,
             child: fade,
             builder: (context, child) => Transform.translate(
               offset: Offset(0, 24 * (1 - a.value)),
               child: child,
             ),
           );
         },
       );
}
