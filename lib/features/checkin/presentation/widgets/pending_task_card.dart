import 'package:task/core/imports/core_imports.dart';

class PendingTaskCard extends StatelessWidget {
  final String taskStatus;
  final VoidCallback? onTap;

  const PendingTaskCard({
    super.key,
    required this.taskStatus,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tt = context.typography;
    final isPending = taskStatus == 'pending';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: AppBorders.card,
        side: BorderSide(
          color: isPending
              ? cs.primary.withValues(alpha: 0.5)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: InkWell(
        borderRadius: AppBorders.card,
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.lg.w),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(AppSpacing.sm.w),
                decoration: BoxDecoration(
                  color: isPending
                      ? cs.primaryContainer
                      : cs.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isPending
                      ? Icons.pending_actions_rounded
                      : Icons.check_circle_rounded,
                  color: cs.primary,
                ),
              ),
              SizedBox(width: AppSpacing.md.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.dashboard_weekly_checkin,
                      style: tt.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      isPending
                          ? context.l10n.dashboard_checkin_pending_desc
                          : context.l10n.dashboard_checkin_completed_desc,
                      style: tt.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (isPending)
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16.sp,
                  color: cs.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
