import 'package:flutter/material.dart';

import 'core/store.dart';
import 'core/ui.dart';
import 'features/checkout.dart';
import 'features/commerce.dart';
import 'features/discovery.dart';
import 'features/support.dart';

class FrootsApp extends StatefulWidget {
  const FrootsApp({super.key, this.initialRoute, this.preview = false});
  final String? initialRoute;
  final bool preview;

  @override
  State<FrootsApp> createState() => _FrootsAppState();
}

class _FrootsAppState extends State<FrootsApp> {
  late final Store store = Store(
    preview: widget.preview || Uri.base.queryParameters['preview'] == '1',
  );

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buttons = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(28),
    );
    return StoreScope(
      store: store,
      child: MaterialApp(
        title: 'Froots',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: coral).copyWith(
            primary: coral,
            onPrimary: Colors.white,
            surface: Colors.white,
            onSurface: ink,
            error: const Color(0xffac2135),
          ),
          scaffoldBackgroundColor: Colors.white,
          fontFamily: 'Roboto',
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              shape: buttons,
              minimumSize: const Size(112, 45),
              padding: const EdgeInsets.symmetric(horizontal: 18),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xffba3442),
              side: const BorderSide(color: coral, width: 2),
              shape: buttons,
              minimumSize: const Size(112, 45),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xffa72e3c),
            ),
          ),
          visualDensity: VisualDensity.standard,
          inputDecorationTheme: const InputDecorationTheme(
            labelStyle: TextStyle(color: muted),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: line),
            ),
          ),
        ),
        initialRoute: widget.initialRoute ?? Uri.base.queryParameters['screen'],
        onGenerateInitialRoutes: (route) => [
          _route(RouteSettings(name: route)),
        ],
        onGenerateRoute: _route,
      ),
    );
  }

  Route<void> _route(RouteSettings settings) {
    final uri = Uri.tryParse(settings.name ?? '/') ?? Uri(path: '/');
    final path = uri.path;
    final category = Category.values
        .where((c) => c.name == uri.queryParameters['category'])
        .firstOrNull;
    Widget shop(int variant) => ShopPage(
      variant: variant,
      startingCategory: category,
      query: uri.queryParameters['q'] ?? '',
    );
    final page = switch (path) {
      '/landing-2' => const LandingPage(variant: 2),
      '/landing-3' => const LandingPage(variant: 3),
      '/landing-4' => const LandingPage(variant: 4),
      '/hero' => const LandingPage(variant: 5),
      '/hero-photo' => const LandingPage(variant: 6),
      '/shop' => shop(1),
      '/shop-2' => shop(2),
      '/shop-3' => shop(3),
      '/cart' => const CartPage(),
      '/cart-classic' => const CartPage(classic: true),
      '/shipping' => const CheckoutPage(),
      '/payment' => const CheckoutPage(payment: true),
      '/wishlist' => const WishlistPage(),
      '/contact' => const ContactPage(),
      '/sign-in' => const SignInPage(),
      '/register' => const SignInPage(register: true),
      '/faq' => const FaqPage(),
      '/recipes' => const RecipesPage(),
      '/layouts' => const LayoutsPage(),
      '/menu' ||
      '/preferences' ||
      '/newsletter' ||
      '/sign-in-dialog' => const LandingPage(variant: 0),
      '/product' => shop(1),
      _ => const LandingPage(),
    };

    Widget view = page;
    if (path == '/product') {
      view = ScreenOverlay(
        background: page,
        child: ProductDetail(
          product:
              productById(uri.queryParameters['id'] ?? 'combo1') ??
              products.first,
        ),
      );
    } else if (path == '/newsletter') {
      view = ScreenOverlay(background: page, child: const NewsletterDialog());
    } else if (path == '/sign-in-dialog') {
      view = ScreenOverlay(background: page, child: const SignInCard());
    } else if (path == '/menu' || path == '/preferences') {
      view = ScreenOverlay(
        background: page,
        panel: path == '/menu' ? Panel.menu : Panel.preferences,
        child: path == '/menu' ? const MenuPanel() : const PreferencesPanel(),
      );
    }
    final result = view;
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => result,
    );
  }
}
