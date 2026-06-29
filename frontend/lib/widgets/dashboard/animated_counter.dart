import 'package:flutter/material.dart';

class AnimatedCounter extends StatelessWidget {
  final double value;
  final Duration duration;
  final String prefix;
  final String suffix;
  final bool isInteger;
  final TextStyle? style;

  const AnimatedCounter({
    super.key,
    required this.value,
    this.duration = const Duration(milliseconds: 1400),
    this.prefix = "",
    this.suffix = "",
    this.isInteger = true,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(
        begin: 0,
        end: value,
      ),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, child) {
        return Text(
          isInteger
              ? "$prefix${animatedValue.toInt()}$suffix"
              : "$prefix${animatedValue.toStringAsFixed(2)}$suffix",
          style: style,
        );
      },
    );
  }
}
