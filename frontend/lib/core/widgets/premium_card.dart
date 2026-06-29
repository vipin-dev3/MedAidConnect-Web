import 'package:flutter/material.dart';

class PremiumCard extends StatelessWidget {
  final Widget child;

  const PremiumCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Padding(
        padding: const EdgeInsets.all(
          18,
        ),
        child: child,
      ),
    );
  }
}
