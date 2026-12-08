import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Skupno gradientno ozadje. Z [barva] se rahlo obarva (npr. v barvo
/// igralca na vrsti), sprememba barve pa je animirana, da je menjava
/// igralca takoj opazna.
class Ozadje extends StatelessWidget {
  const Ozadje({super.key, required this.child, this.barva});

  final Widget child;
  final Color? barva;

  @override
  Widget build(BuildContext context) {
    final b = barva;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: b == null ? Alignment.topLeft : Alignment.topCenter,
          end: b == null ? Alignment.bottomRight : Alignment.bottomCenter,
          colors: b == null
              ? const [Color(0xFF181430), AppTheme.ozadje, Color(0xFF241634)]
              : [
                  Color.lerp(AppTheme.ozadje, b, 0.30)!,
                  AppTheme.ozadje,
                  Color.lerp(AppTheme.ozadje, b, 0.16)!,
                ],
        ),
      ),
      child: child,
    );
  }
}
