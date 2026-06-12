import 'package:task/core/imports/imports.dart';
import 'core/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.init();

  runApp(
    const StateWrapper(
      child: App(),
    ),
  );
}
