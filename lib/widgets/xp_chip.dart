import 'package:flutter/material.dart';

class XpChip extends StatelessWidget {
  final int xp;
  final int streak;
  final int level;

  const XpChip({
    super.key,
    required this.xp,
    required this.streak,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _pill(Icons.bolt, "$xp"),
        const SizedBox(width: 6),
        _pill(Icons.local_fire_department, "$streak"),
        const SizedBox(width: 6),
        _pill(Icons.emoji_events, "L$level"),
      ],
    );
  }

  Widget _pill(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 5),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
