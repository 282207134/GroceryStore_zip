import 'package:flutter/material.dart';

import '../core/frame.dart';
import '../core/store.dart';
import '../core/ui.dart';
import 'product_widgets.dart';

void _zip(BuildContext context, String value) {
  if (RegExp(r'^\d{5}$').hasMatch(value.trim())) {
    go(context, '/shop');
  } else {
    notice(context, 'Enter a five-digit ZIP code.');
  }
}

void subscribe(BuildContext context, String email, {bool close = false}) {
  final error = emailError(email);
  if (error != null) {
    notice(context, error);
    return;
  }
  if (close) dismiss(context);
  notice(context, 'You’re subscribed for this demo session.');
}

class LandingPage extends StatelessWidget {
  const LandingPage({super.key, this.variant = 1});
  final int variant;

  @override
  Widget build(BuildContext context) => PageFrame(
    headerColor: variant == 6 ? const Color(0xffedf3f5) : lime,
    authLinks: variant == 1 || variant == 3,
    stateHeader: variant == 0,
    footer: variant < 5,
    children: [
      if (variant == 0 || variant == 1 || variant == 4) const CookingHero(),
      if (variant == 2 || variant == 3 || variant >= 5)
        DeliveryHero(variant: variant),
      if (variant == 2 || variant == 3 || variant == 4)
        HowItWorks(boxed: variant == 3, vertical: variant == 4),
      if (variant == 0 || variant == 2) CategoriesBlock(compact: variant == 0),
      if (variant == 1) ...[
        Content(
          top: 50,
          bottom: 38,
          child: ProductSection(
            title: 'Bestsellers',
            items: products.take(4).toList(),
          ),
        ),
        const Content(bottom: 44, child: Promotions()),
        Content(
          bottom: 45,
          child: ProductSection(
            title: 'Combos',
            items: products
                .where((p) => p.category == Category.combos)
                .toList(),
          ),
        ),
        const Content(bottom: 54, child: HomePromos()),
      ],
      if (variant == 3) const Content(bottom: 65, child: NewsletterBlock()),
    ],
  );
}

class CookingHero extends StatelessWidget {
  const CookingHero({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = wide(context);
    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: desktop ? 205 : 180,
            decoration: const BoxDecoration(
              color: lime,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.elliptical(1000, 63),
              ),
            ),
          ),
        ),
        Content(
          top: desktop ? 36 : 16,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final copy = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText('Cook amazing meals', size: desktop ? 40 : 32),
                  SizedBox(height: desktop ? 34 : 16),
                  CapsuleField(
                    label: 'Search',
                    icon: Icons.search_rounded,
                    color: Colors.white,
                    onSubmit: (value) => go(context, shopRoute(term: value)),
                  ),
                  if (!desktop) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => go(context, '/shop'),
                      child: const Text('Browse the shop'),
                    ),
                  ],
                ],
              );
              final art = Art(
                'cooking',
                width: desktop ? 406 : constraints.maxWidth,
                height: desktop ? 294 : 164,
              );
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: mist,
                  borderRadius: BorderRadius.circular(desktop ? 44 : 32),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    desktop ? 84 : 22,
                    desktop ? 10 : 26,
                    desktop ? 32 : 22,
                    8,
                  ),
                  child: desktop
                      ? Row(
                          children: [
                            Expanded(child: copy),
                            Flexible(child: art),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [copy, const SizedBox(height: 4), art],
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class DeliveryHero extends StatelessWidget {
  const DeliveryHero({super.key, required this.variant});
  final int variant;

  @override
  Widget build(BuildContext context) {
    final desktop = wide(context);
    final simple = variant == 2;
    final photo = variant == 6;
    final full = variant >= 5;
    final copy = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: 'Quick ',
            children: const [
              TextSpan(
                text: 'organic food',
                style: TextStyle(color: Color(0xffc63c4a)),
              ),
              TextSpan(text: '\ndelivery to your door'),
            ],
          ),
          style: heading(desktop ? (full ? 46 : 41) : 33),
        ),
        const SizedBox(height: 20),
        const Text(
          'Shop fresh produce from local farms and have your groceries delivered to your door.',
          style: TextStyle(fontSize: 16, height: 1.6),
        ),
        const SizedBox(height: 22),
        if (simple)
          Pill('Try now', () => go(context, '/shop'))
        else ...[
          CapsuleField(
            color: Colors.white,
            label: 'Enter Zip Code',
            icon: Icons.location_on_outlined,
            keyboardType: TextInputType.number,
            onSubmit: (value) => _zip(context, value),
          ),
          if (variant != 6 || desktop) ...[
            const SizedBox(height: 24),
            const Text('Download Froots App'),
            const SizedBox(height: 7),
            Wrap(
              spacing: 8,
              children: [
                for (final (name, badge) in [
                  ('Google Play', 'googleplay'),
                  ('App Store', 'appstore'),
                ])
                  InkWell(
                    onTap: () => notice(
                      context,
                      'Froots is available in this local demo.',
                    ),
                    child: Semantics(
                      button: true,
                      label: name,
                      child: Art(badge, width: 112),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ],
    );
    final art = Art('delivery', height: desktop ? (full ? 345 : 282) : 145);
    final front = Content(
      top: desktop ? (simple ? 45 : 58) : 18,
      bottom: desktop ? (simple ? 24 : 54) : 22,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: simple ? (desktop ? 54 : 22) : 0,
          vertical: simple ? (desktop ? 35 : 24) : (desktop ? 20 : 14),
        ),
        decoration: simple
            ? BoxDecoration(
                color: mist,
                borderRadius: BorderRadius.circular(44),
              )
            : null,
        child: desktop
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: full ? 504 : (simple ? 290 : 358),
                ),
                child: Row(
                  children: [
                    SizedBox(width: full ? 510 : 455, child: copy),
                    if (!photo) Expanded(child: art),
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  copy,
                  const SizedBox(height: 18),
                  if (!photo) Center(child: art),
                ],
              ),
      ),
    );
    return ColoredBox(
      color: photo ? mist : lime,
      child: photo
          ? Stack(
              children: [
                Positioned.fill(
                  child: Art('photo_hero.jpg', fit: BoxFit.cover),
                ),
                if (!desktop)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.white.withValues(alpha: .84),
                    ),
                  ),
                front,
              ],
            )
          : front,
    );
  }
}

class HowItWorks extends StatelessWidget {
  const HowItWorks({super.key, this.boxed = false, this.vertical = false});
  final bool boxed;
  final bool vertical;

  static const steps = [
    ('plate', 'Fresh and organic', 'Our products come from organic farms.'),
    (
      'computer',
      'Quick search',
      'Find the products you want and add them to your cart.',
    ),
    (
      'bike',
      'Fast shipping',
      'Choose a delivery option that fits your schedule.',
    ),
  ];

  static const orderingSteps = [
    (
      'plate',
      'Quick search',
      'Search for local produce and add it to your cart.',
    ),
    (
      'computer',
      'We’ll prepare your order',
      'Our crew will select the best products for your basket.',
    ),
    (
      'bike',
      'Fast shipping',
      'Choose a delivery option that fits your schedule.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Content(
    top: 55,
    bottom: 55,
    child: Column(
      children: [
        const TitleText('How does it work?', size: 28),
        const SizedBox(height: 30),
        LayoutBuilder(
          builder: (context, constraints) {
            if (vertical || constraints.maxWidth < 580) {
              final items = vertical ? orderingSteps : steps;
              return Column(
                children: [
                  for (var i = 0; i < items.length; i++)
                    Container(
                      constraints: const BoxConstraints(maxWidth: 830),
                      padding: const EdgeInsets.all(20),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: i.isEven ? mist : lime,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          if (i.isEven)
                            Art(items[i].$1, width: wide(context) ? 200 : 95),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 13,
                              ),
                              child: _StepCopy(items[i].$2, items[i].$3),
                            ),
                          ),
                          if (i.isOdd)
                            Art(items[i].$1, width: wide(context) ? 200 : 95),
                        ],
                      ),
                    ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (art, title, description) in steps)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        children: [
                          Container(
                            height: 174,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: boxed ? pink : Colors.white,
                              borderRadius: BorderRadius.circular(38),
                            ),
                            child: Center(
                              child: Art(art, height: 120, width: 205),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 225),
                              child: _StepCopy(
                                title,
                                description,
                                center: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    ),
  );
}

class _StepCopy extends StatelessWidget {
  const _StepCopy(this.title, this.description, {this.center = false});
  final String title;
  final String description;
  final bool center;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 7),
      Text(
        description,
        textAlign: center ? TextAlign.center : TextAlign.start,
        style: const TextStyle(height: 1.5),
      ),
    ],
  );
}

class CategoriesBlock extends StatelessWidget {
  const CategoriesBlock({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) => Content(
    top: 47,
    bottom: 55,
    child: Column(
      children: [
        const TitleText('Products', size: 28),
        const SizedBox(height: 27),
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: compact ? 970 : 620),
          child: Wrap(
            spacing: compact && wide(context) ? 39 : 18,
            runSpacing: 22,
            alignment: WrapAlignment.center,
            children: [
              for (final category in Category.values.take(6))
                SizedBox(
                  width: compact && wide(context) ? 105 : 91,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(23),
                    onTap: () => go(context, shopRoute(category: category)),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: category == Category.fruits
                              ? coral
                              : mist,
                          child: Art(
                            category.icon,
                            width: 29,
                            color: category == Category.fruits
                                ? Colors.white
                                : ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(category.label, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 31),
        Pill('Start browsing', () => go(context, '/shop')),
      ],
    ),
  );
}

class Promotions extends StatefulWidget {
  const Promotions({super.key, this.shop = false});
  final bool shop;

  @override
  State<Promotions> createState() => _PromotionsState();
}

class _PromotionsState extends State<Promotions> {
  int active = 0;

  static const promos = [
    ('berries.jpg', 'Fresh fruit', Category.fruits),
    ('promo_coffee.jpg', 'Good morning', Category.grains),
    ('promo3.jpg', 'Pantry essentials', Category.oils),
    ('promo_grains.jpg', 'Grains & pulses', Category.grains),
  ];

  Widget tile(int index, {bool large = false}) {
    final position = index % promos.length;
    final (art, title, category) =
        promos[widget.shop ? const [1, 3, 2, 0][position] : position];
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Art(art, fit: BoxFit.cover),
          if (large)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.center,
                  colors: [Color(0xb8000000), Colors.transparent],
                ),
              ),
            ),
          if (large)
            Positioned(
              bottom: 24,
              left: 24,
              right: 24,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText(title, size: 28, color: Colors.white),
                  const SizedBox(height: 12),
                  Pill(
                    'Shop now',
                    () => go(context, shopRoute(category: category)),
                  ),
                ],
              ),
            )
          else
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => go(context, shopRoute(category: category)),
                child: Semantics(label: title, button: true),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final desktop = wide(context);
    final height = desktop ? (widget.shop ? 328.0 : 325.0) : 225.0;
    Widget arrow(bool back) => IconButton.filledTonal(
      tooltip: back ? 'Previous promotion' : 'Next promotion',
      onPressed: () => setState(() {
        active = (active + (back ? -1 : 1)) % promos.length;
      }),
      icon: Icon(back ? Icons.chevron_left : Icons.chevron_right),
    );
    return Column(
      children: [
        SizedBox(
          height: height,
          child: desktop
              ? Row(
                  children: [
                    Expanded(
                      flex: widget.shop ? 1 : 2,
                      child: tile(active, large: !widget.shop),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: widget.shop
                          ? tile(active + 1)
                          : Column(
                              children: [
                                Expanded(child: tile(active + 1)),
                                const SizedBox(height: 14),
                                Expanded(child: tile(active + 2)),
                              ],
                            ),
                    ),
                    if (widget.shop) ...[
                      const SizedBox(width: 14),
                      Expanded(child: tile(active + 2)),
                    ],
                  ],
                )
              : tile(active, large: true),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            arrow(true),
            for (var i = 0; i < promos.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.circle,
                  size: 8,
                  color: i == active ? coral : line,
                ),
              ),
            arrow(false),
          ],
        ),
      ],
    );
  }
}

class NewsletterBlock extends StatelessWidget {
  const NewsletterBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = wide(context);
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const TitleText('Get the latest offers\nand combos!', size: 30),
        const SizedBox(height: 10),
        const Text('Subscribe to our newsletter and stay up to date.'),
        const SizedBox(height: 13),
        CapsuleField(
          label: 'Enter your email',
          color: Colors.white,
          keyboardType: TextInputType.emailAddress,
          onSubmit: (email) => subscribe(context, email),
        ),
      ],
    );
    return Container(
      padding: EdgeInsets.all(desktop ? 38 : 22),
      decoration: BoxDecoration(
        color: mist,
        borderRadius: BorderRadius.circular(36),
      ),
      child: desktop
          ? Row(
              children: [
                const Expanded(child: Art('computer', height: 137)),
                Expanded(child: copy),
              ],
            )
          : copy,
    );
  }
}

class HomePromos extends StatelessWidget {
  const HomePromos({super.key});

  @override
  Widget build(BuildContext context) {
    final cards = [
      ('Find the best\nrecipes', 'Start cooking!', 'recipes', '/recipes'),
      ('Subscribe to our\nnewsletter!', 'Subscribe', 'mail', '/newsletter'),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth > 680;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            for (final (title, label, art, route) in cards)
              Container(
                width: desktop
                    ? (constraints.maxWidth - 16) / 2
                    : constraints.maxWidth,
                constraints: const BoxConstraints(minHeight: 196),
                decoration: BoxDecoration(
                  color: mist,
                  borderRadius: BorderRadius.circular(32),
                ),
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Expanded(
                      flex: 6,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TitleText(title, size: desktop ? 26 : 21),
                          const SizedBox(height: 16),
                          Pill(label, () => go(context, route)),
                        ],
                      ),
                    ),
                    Expanded(flex: 5, child: Art(art, height: 158)),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
