import 'package:flutter_test/flutter_test.dart';

import 'package:task/core/app.dart';
import 'package:task/shared/shared.dart';

void main() {
  testWidgets('App should build', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    SharedPreferences.setMockInitialValues({});
    await StorageService.instance.init();
    await tester.binding.setSurfaceSize(const Size(375, 812));
    await ScreenUtil.ensureScreenSize();

    await tester.pumpWidget(
      const StateWrapper(
        child: App(),
      ),
    );

    // Advance time to flush MockApiClient's Future.delayed(500ms) timer,
    // then pump frames until the widget tree settles.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 100));

    // Verify that our base app builds successfully.
    expect(find.byType(App), findsOneWidget);
    addTearDown(() => tester.binding.setSurfaceSize(const Size(800, 600)));
  });
}
