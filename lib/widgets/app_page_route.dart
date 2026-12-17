import 'package:flutter/material.dart';

/// Never fade in a waiting message. Only the confirmed result fades in.
PageRoute<T> appPageRoute<T>(
  BuildContext context,
  Widget page, {
  bool immediate = false,
  bool fade = false,
}) {
  final reduced = MediaQuery.disableAnimationsOf(context);
  if (!immediate && !fade && !reduced) {
    return MaterialPageRoute<T>(builder: (_) => page);
  }
  final duration =
      reduced || immediate ? Duration.zero : const Duration(milliseconds: 160);
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (_, _, _) => page,
    transitionsBuilder:
        (_, animation, _, child) =>
            duration == Duration.zero
                ? child
                : FadeTransition(opacity: animation, child: child),
  );
}
