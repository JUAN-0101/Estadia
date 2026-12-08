import 'package:flutter/material.dart';

class AppRoutes {
  static Route<T> suave<T>(Widget pagina) {
    return PageRouteBuilder<T>(
      pageBuilder: (_, _, _) => pagina,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      transitionsBuilder: (_, animacion, _, child) {
        final curva = CurvedAnimation(
          parent: animacion,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.05, 0),
              end: Offset.zero,
            ).animate(curva),
            child: child,
          ),
        );
      },
    );
  }
}
