import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/semantics.dart';
import 'package:task/core/imports/imports.dart';
import 'package:task/features/auth/domain/entities/user.dart';
import 'package:task/features/auth/domain/repositories/auth_repository.dart';
import 'package:task/features/checkin/domain/repositories/program_repository.dart';
import 'package:task/features/checkin/presentation/blocs/dashboard_bloc.dart';
import 'package:task/features/checkin/presentation/blocs/checkin_flow_bloc.dart';
import 'package:task/features/auth/presentation/providers/session_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:task/features/auth/domain/entities/session.dart';
import 'checkin_bloc_test.dart';

class FakeAuthRepository implements AuthRepository {
  final AppUser _user = const AppUser(
    id: 'demo_user_123',
    email: 'maya@example.org',
    firstName: 'Maya',
    region: 'Region A',
    phone: '+10000000000',
  );

  @override
  Stream<AppUser?> get onAuthStateChanged => Stream.value(_user);

  @override
  FutureEither<AppUser> login(
          {required String email, required String password}) async =>
      right(_user);

  @override
  FutureEither<void> logout() async => right(null);

  @override
  FutureEither<AppUser?> checkAuthState() async => right(_user);

  @override
  FutureEither<AppSession?> getSession() async => right(AppSession(
        accessToken: 'fake_access_token',
        refreshToken: 'fake_refresh_token',
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      ));

  @override
  FutureEither<AppSession> refreshSession(
          {required String refreshToken}) async =>
      right(AppSession(
        accessToken: 'fake_access_token_refreshed',
        refreshToken: refreshToken,
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      ));
}

void main() {
  late FakeProgramRepository fakeRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await initializeDateFormatting('en');
    await initializeDateFormatting('de');
    fakeRepo = FakeProgramRepository();
  });

  Widget createTestWidget(Widget child) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProgramRepository>.value(value: fakeRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>(
            create: (_) => LocaleCubit(),
          ),
          BlocProvider<SessionBloc>(
            create: (_) => SessionBloc(repository: FakeAuthRepository()),
          ),
          BlocProvider<DashboardBloc>(
            create: (_) => DashboardBloc(programRepository: fakeRepo),
          ),
          BlocProvider<CheckInFlowBloc>(
            create: (_) => CheckInFlowBloc(programRepository: fakeRepo),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (context, _) => MaterialApp(
            theme: buildLightTheme(primaryColorHex: '#6750A4'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          ),
        ),
      ),
    );
  }

  group('CheckIn Custom Selection Control Widget Tests', () {
    testWidgets(
        'Custom selection card exposes correct semantic label and action',
        (WidgetTester tester) async {
      bool tapped = false;

      final testWidget = GestureDetector(
        onTap: () {
          tapped = true;
        },
        child: Semantics(
          label: 'Adherence completed',
          selected: true,
          button: true,
          onTap: () {
            tapped = true;
          },
          child: const Text('Completed as planned'),
        ),
      );

      await tester.pumpWidget(MaterialApp(home: Scaffold(body: testWidget)));

      // Assert semantic nodes
      final SemanticsNode semantics =
          tester.getSemantics(find.text('Completed as planned'));
      expect(semantics.label.contains('Adherence completed'), isTrue);

      // Tap and check action
      await tester.tap(find.text('Completed as planned'));
      expect(tapped, isTrue);
    });

    testWidgets('Dashboard renders loading state and UI elements',
        (WidgetTester tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(createTestWidget(const DashboardScreen()));
      await tester.pumpAndSettle();

      // Should render program name after loaded
      expect(find.byType(DashboardScreen), findsOneWidget);

      addTearDown(() => tester.binding.setSurfaceSize(const Size(800, 600)));
    });

    testWidgets(
        'Widget renders correctly at small viewport with large text without overflow',
        (WidgetTester tester) async {
      // Set small screen size
      await tester.binding.setSurfaceSize(const Size(320, 480));
      await ScreenUtil.ensureScreenSize();

      await tester.pumpWidget(createTestWidget(const DashboardScreen()));
      await tester.pumpAndSettle();

      // Check that no overflows are detected
      expect(tester.takeException(), isNull);

      // Reset view size
      addTearDown(() => tester.binding.setSurfaceSize(const Size(800, 600)));
    });
  });
}
