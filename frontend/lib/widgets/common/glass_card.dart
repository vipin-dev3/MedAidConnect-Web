import 'dart:ui';

import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;

  final EdgeInsetsGeometry padding;

  final EdgeInsetsGeometry margin;

  final BorderRadius? borderRadius;

  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.margin = const EdgeInsets.symmetric(vertical: 10),
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius =
        borderRadius ??
            BorderRadius.circular(28);

    Widget card = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 12,
          sigmaY: 12,
        ),
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 250,
          ),
          margin: margin,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,

            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: .88),
                Colors.white.withValues(alpha: .68),
              ],
            ),

            border: Border.all(
              color: Colors.white.withValues(alpha: .65),
              width: 1.2,
            ),

            boxShadow: [

              BoxShadow(
                color: Colors.black.withValues(alpha: .05),
                blurRadius: 24,
                offset: const Offset(
                  0,
                  10,
                ),
              ),

              BoxShadow(
                color: const Color(
                  0xFFD4AF37,
                ).withValues(alpha: .08),
                blurRadius: 30,
                spreadRadius: 2,
              ),
            ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      card = InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: card,
      );
    }

    return card;
  }
}
