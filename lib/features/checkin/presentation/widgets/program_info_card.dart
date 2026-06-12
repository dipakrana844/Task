import 'package:task/core/imports/core_imports.dart';
import 'package:task/features/checkin/domain/entities/program_info.dart';

class ProgramInfoCard extends StatelessWidget {
  final ProgramInfo program;
  final String formattedDate;

  const ProgramInfoCard({
    super.key,
    required this.program,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tt = context.typography;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary,
            cs.secondary,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppBorders.card,
      ),
      padding: EdgeInsets.all(AppSpacing.xl.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.id == 'program_001'
                ? context.l10n.dashboard_program_name
                : program.name,
            style: tt.headlineSmall?.copyWith(
              color: cs.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: AppSpacing.sm.w,
            runSpacing: AppSpacing.xs.h,
            children: [
              Text(
                '${context.l10n.dashboard_week} ${program.currentWeek}',
                style: tt.titleMedium?.copyWith(
                  color: cs.onPrimary.withValues(alpha: 0.9),
                ),
              ),
              Text(
                '${context.l10n.dashboard_due}: $formattedDate',
                style: tt.bodyMedium?.copyWith(
                  color: cs.onPrimary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
