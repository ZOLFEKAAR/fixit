import 'package:flutter/material.dart';

import '../core/extensions/context_extensions.dart';
import '../core/theme/app_tokens.dart';
import '../models/booking_status.dart';

/// Icon + word + color, so color is never the only signal.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (label, icon, fg, bg) = switch (status) {
      BookingStatus.pending => (l.statusPending, Icons.hourglass_empty, 0xFF7A4F00, 0xFFFFF1D6),
      BookingStatus.accepted => (l.statusAccepted, Icons.check, 0xFF1E4E8C, 0xFFE3EDF9),
      BookingStatus.onTheWay => (l.statusOnTheWay, Icons.directions_car_outlined, 0xFF4B3BA8, 0xFFECE9FA),
      BookingStatus.inProgress => (l.statusInProgress, Icons.build_outlined, 0xFF0B5F69, 0xFFDDF1F3),
      BookingStatus.completed => (l.statusCompleted, Icons.done_all, 0xFF17663A, 0xFFE1F3E8),
      BookingStatus.cancelled => (l.statusCancelled, Icons.close, 0xFF4A5261, 0xFFEBEEF2),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Color(bg),
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Color(fg)),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(label, style: context.text.labelMedium?.copyWith(color: Color(fg))),
            ),
          ],
        ),
      ),
    );
  }
}
