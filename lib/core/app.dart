import 'package:task/core/imports/core_imports.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final current = _buildMaterialApp(context);
    return ScreenUtilWrapper(child: current);
  }

  Widget _buildMaterialApp(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        return MaterialApp.router(
          title: 'task',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(primaryColorHex: '#4400ff'),
          darkTheme: buildDarkTheme(primaryColorHex: '#4400ff'),
          themeMode: ThemeMode.system,
          routerConfig: appRouter,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          builder: (context, child) {
            Widget current = child!;
            current = SkeletonWrapper(child: current);
            current = SessionListenerWrapper(child: current);
            return current;
          },
        );
      },
    );
  }
}
