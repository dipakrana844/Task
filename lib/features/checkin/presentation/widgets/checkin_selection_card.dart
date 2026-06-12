import 'package:task/core/imports/core_imports.dart';

class CheckInSelectionCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const CheckInSelectionCard({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colors;
    final tt = context.typography;

    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md.h),
      child: Semantics(
        label: label,
        selected: isSelected,
        button: true,
        onTap: onTap,
        child: Card(
          elevation: isSelected ? 4 : 0,
          color: isSelected
              ? cs.primaryContainer.withValues(alpha: 0.3)
              : cs.surfaceContainerHighest.withValues(alpha: 0.5),
          shape: const RoundedRectangleBorder(
            borderRadius: AppBorders.card,
            side: BorderSide(
              color: Colors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: AppBorders.card,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: tt.bodyLarge?.copyWith(
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  if (isSelected)
                    Icon(Icons.check_circle_rounded, color: cs.primary)
                  else
                    Icon(Icons.circle_outlined, color: cs.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
