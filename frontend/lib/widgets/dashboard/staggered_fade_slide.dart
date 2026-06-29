import 'package:flutter/material.dart';

class StaggeredFadeSlide extends StatefulWidget {
  final Widget child;
  final int delay;

  const StaggeredFadeSlide({
    super.key,
    required this.child,
    required this.delay,
  });

  @override
  State<StaggeredFadeSlide> createState() =>
      _StaggeredFadeSlideState();
}

class _StaggeredFadeSlideState
    extends State<StaggeredFadeSlide>
    with SingleTickerProviderStateMixin {

  late AnimationController controller;

  late Animation<double> opacity;

  late Animation<Offset> slide;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    opacity = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOut,
      ),
    );

    slide = Tween<Offset>(
      begin: const Offset(0, .08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: controller,
        curve: Curves.easeOutCubic,
      ),
    );

    Future.delayed(
      Duration(milliseconds: widget.delay),
          () {
        if (mounted) {
          controller.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(
        position: slide,
        child: widget.child,
      ),
    );
  }
}
