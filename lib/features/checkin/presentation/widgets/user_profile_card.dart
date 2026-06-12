import 'package:task/core/imports/core_imports.dart';
import 'package:task/features/auth/domain/entities/user.dart';

class UserProfileCard extends StatelessWidget {
  final AppUser? user;

  const UserProfileCard({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tt = context.typography;

    return Card(
      elevation: 0,
      color: cs.primaryContainer.withValues(alpha: 0.2),
      shape: const RoundedRectangleBorder(
        borderRadius: AppBorders.card,
      ),
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.lg.w),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 180;
            if (isNarrow) {
              return Column(
                children: [
                  CircleAvatar(
                    radius: 24.sp,
                    backgroundColor: cs.primary,
                    child: Text(
                      (user?.firstName ?? 'U').substring(0, 1).toUpperCase(),
                      style: tt.titleMedium?.copyWith(
                        color: cs.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm.h),
                  Text(
                    '${context.l10n.dashboard_welcome}, ${user?.firstName ?? 'User'}!',
                    textAlign: TextAlign.center,
                    style: tt.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${context.l10n.dashboard_region}: ${user?.region ?? 'Region A'}',
                    textAlign: TextAlign.center,
                    style: tt.bodyMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            }

            return Row(
              children: [
                CircleAvatar(
                  radius: 30.sp,
                  backgroundColor: cs.primary,
                  child: Text(
                    (user?.firstName ?? 'U').substring(0, 1).toUpperCase(),
                    style: tt.headlineSmall?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.l10n.dashboard_welcome}, ${user?.firstName ?? 'User'}!',
                        style: tt.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        '${context.l10n.dashboard_region}: ${user?.region ?? 'Region A'}',
                        style: tt.bodyMedium?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
