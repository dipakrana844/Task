import 'package:task/shared/shared.dart';
import 'package:task/core/imports/core_imports.dart';

import 'package:task/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:task/features/auth/domain/repositories/auth_repository.dart';
import 'package:task/features/auth/domain/repositories/session_repository.dart';
import 'package:task/features/auth/presentation/providers/auth_bloc.dart';
import 'package:task/features/auth/presentation/providers/session_bloc.dart';
import 'package:task/features/checkin/data/models/mock_api_client.dart';
import 'package:task/features/checkin/domain/repositories/program_repository.dart';
import 'package:task/features/checkin/data/repositories/program_repository_impl.dart';
import 'package:task/features/checkin/presentation/blocs/dashboard_bloc.dart';
import 'package:task/features/checkin/presentation/blocs/checkin_flow_bloc.dart';
import 'package:task/features/observability/domain/observability_service.dart';

class StateWrapper extends StatelessWidget {
  final Widget child;

  const StateWrapper({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final secureStore = SecureStoreImpl();
    final plainPrefs = PlainPreferencesImpl(StorageService.instance.prefs);
    const clock = SystemClock();
    final observability = ObservabilityService(clock: clock);
    final apiClient = MockApiClient();

    final programRepository = ProgramRepositoryImpl(
      apiClient: apiClient,
      observability: observability,
      onUnauthorized: () {
        final ctx = rootContext;
        if (ctx != null && ctx.mounted) {
          ctx.read<SessionBloc>().add(const SessionLogoutRequested());
        }
      },
    );
    final authRepository = AuthRepositoryImpl(secureStore: secureStore);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<SecureStore>.value(value: secureStore),
        RepositoryProvider<PreferencesStore>.value(value: plainPrefs),
        RepositoryProvider<PlainPreferences>.value(value: plainPrefs),
        RepositoryProvider<Clock>.value(value: clock),
        RepositoryProvider<ObservabilityService>.value(value: observability),
        RepositoryProvider<MockApiClient>.value(value: apiClient),
        RepositoryProvider<ProgramRepository>.value(value: programRepository),
        RepositoryProvider<SessionRepository>.value(value: authRepository),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(
            create: (context) => LocaleCubit(preferences: plainPrefs),
          ),
          BlocProvider<SessionBloc>(
            create: (context) => SessionBloc(repository: authRepository),
          ),
          BlocProvider<DashboardBloc>(
            create: (context) => DashboardBloc(
              programRepository: programRepository,
            ),
          ),
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              repository: authRepository,
            ),
          ),
          BlocProvider<CheckInFlowBloc>(
            create: (context) => CheckInFlowBloc(
              programRepository: programRepository,
              clock: clock,
            ),
          ),
        ],
        child: child,
      ),
    );
  }
}
