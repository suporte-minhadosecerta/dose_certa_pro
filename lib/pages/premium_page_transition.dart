// lib/widgets/premium_page_transition.dart

import 'package:flutter/material.dart';

class PremiumPageRoute extends PageRouteBuilder {
  final Widget page;

  PremiumPageRoute({required this.page})
      : super(
          transitionDuration: const Duration(milliseconds: 220),
          reverseTransitionDuration: const Duration(milliseconds: 180),
          pageBuilder: (_, __, ___) => page,
          transitionsBuilder: (context, animation, _, child) {
            const curve = Curves.easeOutCubic;

            return FadeTransition(
              opacity: animation.drive(
                CurveTween(curve: curve),
              ),
              child: SlideTransition(
                position: animation.drive(
                  Tween(begin: const Offset(0, 0.04), end: Offset.zero)
                      .chain(CurveTween(curve: curve)),
                ),
                child: child,
              ),
            );
          },
        );
}
