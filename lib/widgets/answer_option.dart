import 'package:flutter/material.dart';

class AnswerOption extends StatelessWidget {
  final String text;
  final bool selected;
  final bool correct;
  final bool showResult;
  final VoidCallback onTap;

  const AnswerOption({
    super.key,
    required this.text,
    required this.selected,
    required this.correct,
    required this.showResult,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color border = Colors.grey.shade300;
    Color bg = Colors.white;
    Color txt = Colors.black87;
    IconData? icon;
    Color? iconColor;

    if (showResult) {
      if (correct) {
        border = Colors.green;
        bg = Colors.green.withOpacity(0.15);
        icon = Icons.check_circle;
        iconColor = Colors.green;
      } else if (selected && !correct) {
        border = Colors.red;
        bg = Colors.red.withOpacity(0.15);
        icon = Icons.cancel;
        iconColor = Colors.red;
      }
    } else if (selected) {
      border = Colors.blue;
      bg = Colors.blue.withOpacity(0.10);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: InkWell(
          onTap: showResult ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: 2.5),
              boxShadow: selected && !showResult 
                ? [BoxShadow(color: Colors.blue.withOpacity(0.2), blurRadius: 4, offset: const Offset(0, 2))]
                : [],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: txt,
                    ),
                  ),
                ),
                if (icon != null) Icon(icon, color: iconColor, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}