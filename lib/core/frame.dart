import 'package:flutter/material.dart';

import 'store.dart';
import 'ui.dart';

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.children,
    this.headerColor = Colors.white,
    this.centered = false,
    this.authLinks = false,
    this.stateHeader = false,
    this.footer = true,
  });

  final List<Widget> children;
  final Color headerColor;
  final bool centered;
  final bool authLinks;
  final bool stateHeader;
  final bool footer;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          StoreHeader(
            color: headerColor,
            centered: centered,
            authLinks: authLinks,
            stateHeader: stateHeader,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...children,
                  if (footer) const StoreFooter(),
                  SizedBox(height: MediaQuery.paddingOf(context).bottom),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class StoreHeader extends StatelessWidget {
  const StoreHeader({
    super.key,
    this.color = Colors.white,
    this.centered = false,
    this.authLinks = false,
    this.stateHeader = false,
  });
  final Color color;
  final bool centered;
  final bool authLinks;
  final bool stateHeader;

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= 970;
    final store = StoreScope.of(context);
    final route = Uri.tryParse(ModalRoute.of(context)?.settings.name ?? '')
        ?.path;
    void open(String name) {
      if (route == name) {
        if (name == '/menu' || name == '/preferences') dismiss(context);
      } else {
        go(context, name);
      }
    }

    final logo = Semantics(
      label: 'Froots home',
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => open('/'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Art('logo', width: desktop ? 138 : 108),
        ),
      ),
    );
    if (centered) {
      return ColoredBox(
        color: color,
        child: SizedBox(
          height: desktop ? 80 : 62,
          width: double.infinity,
          child: Center(child: logo),
        ),
      );
    }

    final nav = Wrap(
      spacing: stateHeader ? 48 : 22,
      alignment: WrapAlignment.center,
      children: [
        for (final (label, target) in [
          ('About', '/landing-4'),
          ('Delivery', '/landing-2'),
          ('Shop', '/shop'),
          ('Contact', '/contact'),
          ('FAQ', '/faq'),
        ])
          TextButton(
            style: TextButton.styleFrom(foregroundColor: ink),
            onPressed: () => open(target),
            child: Text(label),
          ),
      ],
    );
    final menu = IconButton(
      onPressed: () => open('/menu'),
      icon: const Icon(Icons.menu_rounded),
      tooltip: 'Open menu',
    );
    final options = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (desktop && authLinks && store.account == null) ...[
          Pill('Sign up', () => open('/register')),
          const SizedBox(width: 12),
          Pill('Log in', () => open('/sign-in-dialog'), outline: true),
          const SizedBox(width: 8),
        ],
        if (desktop && !stateHeader)
          IconButton(
            onPressed: () => open('/wishlist'),
            tooltip: 'Wishlist',
            icon: const Icon(Icons.favorite_border),
          ),
        if ((!desktop || !authLinks || store.account != null) && !stateHeader)
          IconButton(
            onPressed: () => open('/sign-in'),
            tooltip: 'Account',
            icon: const Icon(Icons.account_circle_outlined),
          ),
        if (stateHeader || desktop && !authLinks)
          IconButton(
            onPressed: () => open('/preferences'),
            tooltip: 'Preferences',
            icon: const Icon(Icons.tune, color: coral),
          ),
        IconButton(
          onPressed: () => open('/cart'),
          tooltip: 'Shopping cart',
          icon: Badge(
            isLabelVisible: store.count > 0,
            backgroundColor: coral,
            label: ExcludeSemantics(child: Text('${store.count}')),
            child: const Icon(Icons.shopping_cart_outlined),
          ),
        ),
      ],
    );
    return ColoredBox(
      color: color,
      child: Content(
        child: Column(
          children: [
            SizedBox(
              height: desktop ? 80 : 62,
              child: Row(
                children: [
                  if (!desktop || stateHeader) menu,
                  if (stateHeader && desktop) const Spacer(),
                  logo,
                  if (stateHeader || !desktop)
                    const Spacer()
                  else
                    Expanded(child: nav),
                  options,
                ],
              ),
            ),
            if (desktop && stateHeader) SizedBox(height: 56, child: nav),
          ],
        ),
      ),
    );
  }
}

class StoreFooter extends StatelessWidget {
  const StoreFooter({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: mist,
    child: Content(
      top: 25,
      bottom: 25,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 24,
        runSpacing: 12,
        children: [
          const Art('logo', width: 120),
          Wrap(
            children: [
              TextButton(
                onPressed: () => go(context, '/contact'),
                child: const Text('help@froots.com'),
              ),
              TextButton(
                onPressed: () => go(context, '/faq'),
                child: const Text('Help'),
              ),
              TextButton(
                onPressed: () => go(context, '/layouts'),
                child: const Text('Design layouts'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
