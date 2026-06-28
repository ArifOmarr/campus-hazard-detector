import 'package:flutter/material.dart';
import '../models/hazard_detection_result.dart';
import '../theme/app_theme.dart';

/// A pill-shaped badge showing severity with color + icon + label,
/// e.g. a red "HIGH" badge or a green "LOW" badge.
class SeverityBadge extends StatelessWidget {
  final HazardSeverity severity;

  const SeverityBadge({super.key, required this.severity});

  @override
  Widget build(BuildContext context) {
    final style = styleForSeverity(severity);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 18, color: style.color),
          const SizedBox(width: 6),
          Text(
            style.label,
            style: TextStyle(
              color: style.color,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
