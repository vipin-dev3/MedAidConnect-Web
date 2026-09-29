import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A wrapper widget that smoothly animates elevation, scale, and border glow
/// when the user hovers over it with a mouse on Web and Desktop.
class HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final double elevation;
  final double hoverElevation;
  final Color? hoverBorderColor;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;

  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.elevation = 0,
    this.hoverElevation = 8,
    this.hoverBorderColor,
    this.margin,
    this.padding,
    this.backgroundColor,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? BorderRadius.circular(24);
    final borderColor = widget.hoverBorderColor ?? AppColors.primaryGold.withOpacity(0.4);

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: widget.margin,
          padding: widget.padding,
          transform: _isHovered ? (Matrix4.identity()..translate(0, -5, 0)) : Matrix4.identity(),
          decoration: BoxDecoration(
            color: widget.backgroundColor ?? Colors.white,
            borderRadius: radius,
            border: Border.all(
              color: _isHovered ? borderColor : Colors.black.withOpacity(0.04),
              width: _isHovered ? 1.5 : 1.0,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? AppColors.primaryGold.withOpacity(0.12)
                    : Colors.black.withOpacity(0.03),
                blurRadius: _isHovered ? 24 : 10,
                offset: _isHovered ? const Offset(0, 12) : const Offset(0, 4),
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
