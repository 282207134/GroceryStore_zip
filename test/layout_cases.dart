import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:froots/app.dart';
import 'package:froots/features/support.dart';

void loadTestFonts() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final (family, file) in [
      ('Josefin Sans', 'JosefinSans'),
      ('Roboto', 'Roboto'),
    ]) {
      await (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
    }
  });
}

void verifyLayouts(String section) {
  loadTestFonts();
  for (final (title, route) in LayoutsPage.sections[section]!) {
    for (final width in [360.0, 1280.0]) {
      testWidgets('$title renders at ${width.round()} px', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 820);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(FrootsApp(initialRoute: route, preview: true));
        await tester.pumpAndSettle();
        expect(find.byType(Scaffold), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      });
    }
  }
}
