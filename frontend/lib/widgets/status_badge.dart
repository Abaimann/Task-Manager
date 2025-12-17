import 'package:flutter/material.dart';

class StatusBadge extends StatelessWidget {
  final bool isCompleted;

  const StatusBadge({Key? key, required this.isCompleted}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isCompleted
            ? const Color(0xFF10B981).withOpacity(0.1)
            : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isCompleted ? 'Done' : 'Pending',
        style: TextStyle(
          fontSize: 11,
          color: isCompleted ? const Color(0xFF10B981) : Colors.orange.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}