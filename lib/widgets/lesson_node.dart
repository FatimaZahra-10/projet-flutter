import 'package:flutter/material.dart';
import '../models/lesson.dart';

class LessonNode extends StatelessWidget {
  final Lesson lesson;
  final bool unlocked;
  final bool done;
  final VoidCallback onTap;

  const LessonNode({
    super.key,
    required this.lesson,
    required this.unlocked,
    required this.done,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color color;
    IconData icon;

    if (done) {
      color = Colors.green;
      icon = Icons.check;
    } else if (unlocked) {
      color = Colors.blue;
      icon = Icons.play_arrow;
    } else {
      color = Colors.grey;
      icon = Icons.lock;
    }

    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 36,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            lesson.title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
