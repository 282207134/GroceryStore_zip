import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:froots/app.dart';
import 'package:froots/core/store.dart';

import 'layout_cases.dart';

void main() {
  loadTestFonts();

  test('cart totals are derived from cents, promo and fulfillment', () {
    final store = Store(preview: true);
    addTearDown(store.dispose);
    expect(store.subtotal, 1540);
    expect(store.tax, 431);
    expect(store.total, 1971);
    expect(store.applyPromo(' froots10 '), isTrue);
    expect(store.discount, 154);
    expect(store.total, 1774);
    store.shipping = const Shipping(
      'Emma',
      'Main St',
      'New York',
      '10020',
      true,
    );
    expect(store.delivery, 499);
    expect(store.total, 2273);
    store.placeOrder();
    expect(store.total, 0);
    expect(store.shipping, isNull);
  });

  testWidgets('catalog cart leads through shipping and demo payment', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const FrootsApp(initialRoute: '/shop', preview: true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save Berries'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove Berries from wishlist'), findsOneWidget);
    await tester.tap(find.text('Add to cart').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Shopping cart'));
    await tester.pumpAndSettle();
    expect(find.text('Berries'), findsOneWidget);
    await tester.tap(find.text('Continue to checkout'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Continue'));
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.tap(find.widgetWithText(FilledButton, 'Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Demo order confirmed'), findsOneWidget);
  });
}
