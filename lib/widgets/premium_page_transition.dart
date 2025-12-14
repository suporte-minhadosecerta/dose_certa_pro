import 'package:flutter/material.dart';

class PremiumPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  PremiumPageRoute({required this.page})
      : super(
          opaque: true,
          transitionDuration: const Duration(milliseconds: 340),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const curve = Curves.easeOutCubic;

            return FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: Curves.easeOut),
              ),
              child: SlideTransition(
                position: animation.drive(
                  Tween(begin: const Offset(0.05, 0.04), end: Offset.zero)
                      .chain(CurveTween(curve: curve)),
                ),
                child: child,
              ),
            );
          },
        );
}
