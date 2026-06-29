import 'package:flutter/material.dart';

class DonationChip extends StatelessWidget {
  final String amount;
  final bool selected;
  final VoidCallback onTap;

  const DonationChip({
    super.key,
    required this.amount,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(right: 10, bottom: 10),
      child: ChoiceChip(
        label: Text(
          amount,
          style: TextStyle(
            color:
            selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        selected: selected,
        selectedColor: const Color(0xFFD4AF37),
        backgroundColor: Colors.white,
        side: BorderSide(
          color: selected
              ? const Color(0xFFD4AF37)
              : Colors.grey.shade300,
        ),
        onSelected: (_) => onTap(),
      ),
    );
  }
}
