import 'package:task/core/imports/core_imports.dart';
import 'package:intl/intl.dart';
import '../../domain/repositories/program_repository.dart';
import '../../domain/entities/checkin_history_item.dart';
import '../../domain/entities/checkin_parser.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final FutureEither<List<CheckInHistoryItem>> _historyFuture;

  @override
  void initState() {
    super.initState();

    final repo = context.read<ProgramRepository>();
    _historyFuture = repo.getHistory();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        title: Text(
          context.l10n.history_title,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () {
            context.go(AppRoutes.home);
          },
        ),
      ),
      body: FutureBuilder<Either<Failure, List<CheckInHistoryItem>>>(
        future: _historyFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Text(
                context.l10n.history_load_error,
                style: textTheme.bodyLarge,
              ),
            );
          }

          final result = snapshot.data!;
          return result.fold(
            (failure) => Center(
              child: Text(
                failure.message,
                style: textTheme.bodyLarge?.copyWith(color: colorScheme.error),
              ),
            ),
            (historyList) {
              if (historyList.isEmpty) {
                return Center(
                  child: Text(
                    context.l10n.history_empty_state,
                    style: textTheme.bodyLarge,
                  ),
                );
              }

              final sortedHistory = List<CheckInHistoryItem>.from(historyList)
                ..sort((a, b) => b.date.compareTo(a.date));

              final validScores = sortedHistory
                  .where((item) => item.progressValue != null)
                  .toList();
              final averageScore = validScores.isNotEmpty
                  ? (validScores
                          .map((item) => item.progressValue!)
                          .reduce((a, b) => a + b) /
                      validScores.length)
                  : null;

              final formattedAverage = CheckinParser.formatNumeric(
                  averageScore, Localizations.localeOf(context).toString());

              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg.w, vertical: AppSpacing.md.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      elevation: 0,
                      color:
                          colorScheme.secondaryContainer.withValues(alpha: 0.2),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppBorders.card,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(AppSpacing.lg.w),
                        child: Column(
                          children: [
                            Text(
                              context.l10n.history_avg_progress,
                              style: textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSecondaryContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: AppSpacing.xs.h),
                            Text(
                              formattedAverage.isNotEmpty
                                  ? formattedAverage
                                  : '--',
                              style: textTheme.displayMedium?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: AppSpacing.lg.h),
                    Text(
                      context.l10n.history_entries,
                      style: textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: AppSpacing.md.h),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: sortedHistory.length,
                      itemBuilder: (context, index) {
                        final item = sortedHistory[index];
                        final formattedProgress = CheckinParser.formatNumeric(
                          item.progressValue,
                          Localizations.localeOf(context).toString(),
                        );
                        final formattedDate = DateFormat.yMMMMd(
                                Localizations.localeOf(context).toString())
                            .format(item.date);

                        return Card(
                          margin: EdgeInsets.only(bottom: AppSpacing.md.h),
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppBorders.card,
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(AppSpacing.lg.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      formattedDate,
                                      style: textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm.w,
                                        vertical: AppSpacing.xs.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.primaryContainer
                                            .withValues(alpha: 0.3),
                                        borderRadius: AppBorders.button,
                                      ),
                                      child: Text(
                                        formattedProgress.isNotEmpty
                                            ? formattedProgress
                                            : 'N/A',
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: AppSpacing.sm.h),
                                Wrap(
                                  spacing: AppSpacing.md.w,
                                  runSpacing: AppSpacing.xs.h,
                                  children: [
                                    _buildLabel(
                                      label: item.adherence
                                          .getLocalizedLabel(context),
                                      icon: Icons.check_circle_outline_rounded,
                                      colorScheme: colorScheme,
                                      textTheme: textTheme,
                                    ),
                                    _buildLabel(
                                      label: item.wellbeing
                                          .getLocalizedLabel(context),
                                      icon:
                                          Icons.sentiment_satisfied_alt_rounded,
                                      colorScheme: colorScheme,
                                      textTheme: textTheme,
                                    ),
                                  ],
                                ),
                                if (item.note != null &&
                                    item.note!.trim().isNotEmpty) ...[
                                  SizedBox(height: AppSpacing.sm.h),
                                  Text(
                                    item.note!,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLabel({
    required String label,
    required IconData icon,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16.sp, color: colorScheme.onSurfaceVariant),
        SizedBox(width: 4.w),
        Text(
          label,
          style: textTheme.bodySmall
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
