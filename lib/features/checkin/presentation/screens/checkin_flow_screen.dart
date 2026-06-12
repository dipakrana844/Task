import 'package:task/core/imports/core_imports.dart';
import 'package:task/features/checkin/presentation/blocs/checkin_flow_bloc.dart';
import '../blocs/dashboard_bloc.dart';
import '../../domain/entities/checkin_enums.dart';
import '../../domain/entities/checkin_parser.dart';
import '../widgets/checkin_selection_card.dart';

class CheckInFlowScreen extends StatefulWidget {
  const CheckInFlowScreen({super.key});

  @override
  State<CheckInFlowScreen> createState() => _CheckInFlowScreenState();
}

class _CheckInFlowScreenState extends State<CheckInFlowScreen> {
  final _progressController = TextEditingController();

  @override
  void dispose() {
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return BlocConsumer<CheckInFlowBloc, CheckInFlowState>(
      listener: (context, state) {
        if (state.status == CheckInFlowStatus.success) {
          showToast(context,
              message: context.l10n.checkin_submit_success, status: 'success');
          context.read<DashboardBloc>().add(const DashboardLoadRequested());

          context.go(AppRoutes.home);
        }
      },
      builder: (context, state) {
        if (_progressController.text != state.draft.progressInput) {
          _progressController.text = state.draft.progressInput;
        }

        return Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: AppBar(
            title: Text(
              context.l10n.checkin_checkin_title,
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () {
                context.go(AppRoutes.home);
              },
            ),
          ),
          body: Stack(
            children: [
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state.currentStep <= 5 && state.currentStep != 4) ...[
                        _buildProgressBar(
                            state.currentStep, colorScheme, context),
                        SizedBox(height: AppSpacing.lg.h),
                      ],
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child:
                              _buildStepContent(state, colorScheme, textTheme),
                        ),
                      ),
                      if (state.status != CheckInFlowStatus.submitting &&
                          state.status != CheckInFlowStatus.failure)
                        _buildNavButtons(state, colorScheme),
                    ],
                  ),
                ),
              ),
              if (state.status == CheckInFlowStatus.submitting)
                ColoredBox(
                  color: colorScheme.surface.withValues(alpha: 0.8),
                  child: Center(
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSpacing.xxl.w,
                          vertical: AppSpacing.xl.h,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            SizedBox(height: AppSpacing.md.h),
                            Text(
                              context.l10n.checkin_submitting,
                              style: textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              if (state.status == CheckInFlowStatus.failure)
                ColoredBox(
                  color: colorScheme.surface,
                  child: SafeArea(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 64.sp,
                            color: colorScheme.error,
                          ),
                          SizedBox(height: AppSpacing.md.h),
                          Text(
                            state.errorMessage ??
                                context.l10n.checkin_submit_failed,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: AppSpacing.xl.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppButton(
                                label: context.l10n.shared_cancel,
                                variant: ButtonVariant.secondary,
                                onPressed: () {
                                  context
                                      .read<CheckInFlowBloc>()
                                      .add(const CheckInResetRequested());
                                  context.go(AppRoutes.home);
                                },
                              ),
                              SizedBox(width: AppSpacing.md.w),
                              if (state.isRetryable)
                                AppButton(
                                  label: context.l10n.shared_retry,
                                  onPressed: () {
                                    context
                                        .read<CheckInFlowBloc>()
                                        .add(const CheckInSubmitRequested());
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(int step, ColorScheme cs, BuildContext context) {
    // Normal step count is 5, but mapping is:
    // 0 -> Progress (Step 1)
    // 1 -> Adherence (Step 2)
    // 2 -> Wellbeing (Step 3)
    // 3 -> Note (Step 4)
    // 4 -> Interstitial (Hidden/not counted in progress bar)
    // 5 -> Summary (Step 5)
    final stepNum = step == 5 ? 5 : step + 1;
    final progress = stepNum / 5.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4.h),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: cs.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
            minHeight: 8.h,
          ),
        ),
        SizedBox(height: AppSpacing.xs.h),
        Text(
          context.l10n.checkin_step_of(stepNum.toString(), '5'),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildStepContent(
      CheckInFlowState state, ColorScheme cs, TextTheme tt) {
    switch (state.currentStep) {
      case 0:
        return _buildProgressStep(state, cs, tt);
      case 1:
        return _buildAdherenceStep(state, cs, tt);
      case 2:
        return _buildWellbeingStep(state, cs, tt);
      case 3:
        return _buildNoteStep(state, cs, tt);
      case 4:
        return _buildSupportInterstitial(cs, tt);
      case 5:
        return _buildSummaryStep(state, cs, tt);
      default:
        return Container();
    }
  }

  Widget _buildProgressStep(
      CheckInFlowState state, ColorScheme cs, TextTheme tt) {
    return SingleChildScrollView(
      key: const ValueKey('progress_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.checkin_question_progress,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AppTextField(
            controller: _progressController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            label: context.l10n.checkin_progress_label,
            hint: 'e.g. 80.4',
            prefixIcon: const Icon(Icons.trending_up_rounded),
            onChanged: (val) {
              context.read<CheckInFlowBloc>().add(
                    CheckInDraftChanged(
                        state.draft.copyWith(progressInput: val)),
                  );
            },
          ),
          if (state.validationError != null) ...[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              _translateValidationError(context, state.validationError!),
              style: TextStyle(color: cs.error, fontSize: 13.sp),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAdherenceStep(
      CheckInFlowState state, ColorScheme cs, TextTheme tt) {
    return SingleChildScrollView(
      key: const ValueKey('adherence_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.checkin_question_adherence,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppSpacing.lg.h),
          ...Adherence.values.map((val) {
            final isSelected = state.draft.adherence == val;
            final label = val.getLocalizedLabel(context);

            return CheckInSelectionCard(
              label: label,
              isSelected: isSelected,
              onTap: () {
                context.read<CheckInFlowBloc>().add(
                      CheckInDraftChanged(state.draft.copyWith(adherence: val)),
                    );
              },
            );
          }),
          if (state.validationError != null) ...[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              _translateValidationError(context, state.validationError!),
              style: TextStyle(color: cs.error, fontSize: 13.sp),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWellbeingStep(
      CheckInFlowState state, ColorScheme cs, TextTheme tt) {
    return SingleChildScrollView(
      key: const ValueKey('wellbeing_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.checkin_question_wellbeing,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppSpacing.lg.h),
          ...Wellbeing.values.map((val) {
            final isSelected = state.draft.wellbeing == val;
            final label = val.getLocalizedLabel(context);

            return CheckInSelectionCard(
              label: label,
              isSelected: isSelected,
              onTap: () {
                context.read<CheckInFlowBloc>().add(
                      CheckInDraftChanged(state.draft.copyWith(wellbeing: val)),
                    );
              },
            );
          }),
          if (state.validationError != null) ...[
            SizedBox(height: AppSpacing.sm.h),
            Text(
              _translateValidationError(context, state.validationError!),
              style: TextStyle(color: cs.error, fontSize: 13.sp),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoteStep(CheckInFlowState state, ColorScheme cs, TextTheme tt) {
    return SingleChildScrollView(
      key: const ValueKey('note_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.checkin_question_note,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppSpacing.sm.h),
          Text(
            context.l10n.checkin_note_hint,
            style: tt.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          SizedBox(height: AppSpacing.lg.h),
          AppTextField(
            maxLines: 4,
            label: context.l10n.checkin_note_label,
            hint: context.l10n.checkin_note_placeholder,
            onChanged: (val) {
              context.read<CheckInFlowBloc>().add(
                    CheckInDraftChanged(state.draft.copyWith(note: val)),
                  );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSupportInterstitial(ColorScheme cs, TextTheme tt) {
    return Center(
      key: const ValueKey('support_step'),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.health_and_safety_rounded,
                size: 80.sp, color: cs.primary),
            SizedBox(height: AppSpacing.lg.h),
            Text(
              context.l10n.checkin_support_needed_title,
              style: tt.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppSpacing.md.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md.w),
              child: Text(
                context.l10n.checkin_support_needed_desc,
                style: tt.bodyLarge?.copyWith(height: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryStep(
      CheckInFlowState state, ColorScheme cs, TextTheme tt) {
    final progress = CheckinParser.parseMixedNumeric(state.draft.progressInput);
    final formattedProgress = CheckinParser.formatNumeric(
        progress, Localizations.localeOf(context).toString());

    return SingleChildScrollView(
      key: const ValueKey('summary_step'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.checkin_summary_title,
            style: tt.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: AppSpacing.lg.h),
          _buildSummaryRow(
              context.l10n.checkin_progress_label, formattedProgress, tt, cs),
          const Divider(),
          _buildSummaryRow(
            context.l10n.checkin_adherence_label,
            state.draft.adherence?.getLocalizedLabel(context) ?? '',
            tt,
            cs,
          ),
          const Divider(),
          _buildSummaryRow(
            context.l10n.checkin_wellbeing_label,
            state.draft.wellbeing?.getLocalizedLabel(context) ?? '',
            tt,
            cs,
          ),
          if (state.draft.note.trim().isNotEmpty) ...[
            const Divider(),
            _buildSummaryRow(
                context.l10n.checkin_note_label, state.draft.note, tt, cs),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
      String title, String value, TextTheme tt, ColorScheme cs) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: tt.bodyMedium?.copyWith(
                color: cs.onSurfaceVariant, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: tt.bodyLarge?.copyWith(fontWeight: FontWeight.normal),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButtons(CheckInFlowState state, ColorScheme cs) {
    final isFirstStep = state.currentStep == 0;
    final isSummary = state.currentStep == 5;

    return Padding(
      padding: EdgeInsets.only(top: AppSpacing.lg.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (!isFirstStep)
            AppButton(
              label: context.l10n.shared_back,
              variant: ButtonVariant.secondary,
              onPressed: () {
                context
                    .read<CheckInFlowBloc>()
                    .add(const CheckInPrevStepRequested());
              },
            )
          else
            const SizedBox.shrink(),
          AppButton(
            label: isSummary
                ? context.l10n.shared_submit
                : context.l10n.shared_next,
            onPressed: () {
              if (isSummary) {
                context
                    .read<CheckInFlowBloc>()
                    .add(const CheckInSubmitRequested());
              } else {
                context
                    .read<CheckInFlowBloc>()
                    .add(const CheckInNextStepRequested());
              }
            },
          ),
        ],
      ),
    );
  }

  String _translateValidationError(BuildContext context, String errorKey) {
    final l10n = context.l10n;
    switch (errorKey) {
      case 'checkin.progress_required':
        return l10n.checkin_progress_required;
      case 'checkin.progress_invalid':
        return l10n.checkin_progress_invalid;
      case 'checkin.adherence_required':
        return l10n.checkin_adherence_required;
      case 'checkin.wellbeing_required':
        return l10n.checkin_wellbeing_required;
      default:
        return errorKey;
    }
  }
}
