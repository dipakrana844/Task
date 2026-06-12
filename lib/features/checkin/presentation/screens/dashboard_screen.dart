import 'package:intl/intl.dart';
import 'package:task/core/imports/core_imports.dart';
import 'package:task/features/auth/presentation/providers/session_bloc.dart';
import 'package:task/features/checkin/presentation/widgets/dashboard_login_view.dart';
import '../blocs/dashboard_bloc.dart';
import '../widgets/user_profile_card.dart';
import '../widgets/program_info_card.dart';
import '../widgets/pending_task_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final sessionState = context.read<SessionBloc>().state;
    context.read<DashboardBloc>().add(DashboardLoadRequested(
          user: sessionState.user,
        ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final sessionState = context.watch<SessionBloc>().state;
    if (sessionState.status == SessionStatus.unauthenticated) {
      return const DashboardLoginView();
    }

    return BlocListener<SessionBloc, SessionState>(
        listenWhen: (prev, next) => prev.status != next.status,
        listener: (context, state) {
          if (state.status == SessionStatus.authenticated) {
            _loadData();
          }
        },
        child: Scaffold(
          backgroundColor: colorScheme.surface,
          appBar: AppBar(
            title: Text(
              context.l10n.dashboard_title,
              style:
                  textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Switch Language',
                icon: const Icon(Icons.language_rounded),
                onPressed: () {
                  context.read<LocaleCubit>().toggleLocale();
                },
              ),
              IconButton(
                tooltip: 'Logout',
                icon: const Icon(Icons.logout_rounded),
                onPressed: () {
                  context
                      .read<SessionBloc>()
                      .add(const SessionLogoutRequested());
                },
              ),
            ],
          ),
          body: BlocConsumer<DashboardBloc, DashboardState>(
            listener: (context, state) {
              if (state.errorMessage != null &&
                  state.status == DashboardStatus.loaded) {
                showToast(context,
                    message: state.errorMessage!, status: 'error');
              }
            },
            builder: (context, state) {
              if (state.status == DashboardStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state.status == DashboardStatus.error &&
                  state.programInfo == null) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl.w),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline_rounded,
                            size: 64.sp, color: colorScheme.error),
                        SizedBox(height: AppSpacing.md.h),
                        Text(
                          state.errorMessage ??
                              context.l10n.dashboard_error_message,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyLarge,
                        ),
                        SizedBox(height: AppSpacing.lg.h),
                        AppButton(
                          label: context.l10n.shared_retry,
                          onPressed: _loadData,
                        ),
                      ],
                    ),
                  ),
                );
              }

              final program = state.programInfo;
              if (program == null) {
                return Center(
                  child: Text(context.l10n.dashboard_empty_state,
                      style: textTheme.bodyLarge),
                );
              }

              final user = state.user;
              final formattedDate =
                  DateFormat.yMMMMd(Localizations.localeOf(context).toString())
                      .format(program.nextCheckinDue);

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<DashboardBloc>().add(DashboardLoadRequested(
                        user: user,
                        isRefresh: true,
                      ));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg.w, vertical: AppSpacing.md.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      UserProfileCard(user: user),
                      SizedBox(height: AppSpacing.lg.h),
                      ProgramInfoCard(
                        program: program,
                        formattedDate: formattedDate,
                      ),
                      SizedBox(height: AppSpacing.xl.h),
                      Text(
                        context.l10n.dashboard_tasks,
                        style: textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: AppSpacing.md.h),
                      PendingTaskCard(
                        taskStatus: program.taskStatus,
                        onTap: program.taskStatus == 'pending'
                            ? () {
                                context.push(AppRoutes.checkIn);
                              }
                            : null,
                      ),
                      SizedBox(height: AppSpacing.lg.h),
                      AppButton(
                        label: context.l10n.dashboard_view_history,
                        onPressed: () {
                          context.push(AppRoutes.history);
                        },
                        variant: ButtonVariant.secondary,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ));
  }
}
