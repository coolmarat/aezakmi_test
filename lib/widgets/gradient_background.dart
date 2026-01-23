import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.5, 0.8),
          radius: 1.5,
          colors: [AppColors.gradientStart, AppColors.background],
          stops: [0.0, 0.7],
        ),
      ),
      child: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0.8, 0.3),
            radius: 1.2,
            colors: [Color(0x40065B6E), Colors.transparent],
            stops: [0.0, 0.6],
          ),
        ),
        child: Container(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.0, 0.5),
              radius: 1.0,
              colors: [Color(0x306366F1), Colors.transparent],
              stops: [0.0, 0.8],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
