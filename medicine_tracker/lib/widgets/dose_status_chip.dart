import 'package:flutter/material.dart';

import '../features/medicines/domain/dose_schedule.dart';

/// Компактний кольоровий статус прийому.
class DoseStatusChip extends StatelessWidget {
  const DoseStatusChip({super.key, required this.status});

  final DoseStatus status;

  Color _color(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return switch (status) {
      DoseStatus.taken => Colors.green.shade700,
      DoseStatus.due => Colors.orange.shade800,
      DoseStatus.missed || DoseStatus.skipped => scheme.error,
      DoseStatus.snoozed => Colors.blue.shade700,
      DoseStatus.pending => scheme.onSurfaceVariant,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
}
