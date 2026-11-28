import 'package:flutter/material.dart';

import '../core/frame.dart';
import '../core/store.dart';
import '../core/ui.dart';
import 'discovery.dart';
import 'product_widgets.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({
    super.key,
    required this.variant,
    this.startingCategory,
    this.query = '',
  });
  final int variant;
  final Category? startingCategory;
  final String query;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  late Category? category = widget.startingCategory;
  late String query = widget.query;
  String sort = 'Featured';
  double maxPrice = 15;
  int limit = 6;
  bool list = false;

  void clear() => setState(() {
    category = null;
    query = '';
    sort = 'Featured';
    maxPrice = 15;
    limit = 6;
  });

  void _cartPreview(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: const Color(0x33000000),
      builder: (context) => Align(
        alignment: Alignment.topRight,
        child: Dialog(
          alignment: Alignment.topRight,
          insetPadding: const EdgeInsets.fromLTRB(14, 75, 18, 18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: const _MiniCart(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final desktop = wide(context);
    final visible = products
        .where(
          (p) =>
              (category == null || p.category == category) &&
              p.cents <= maxPrice * 100 &&
              '${p.name} ${p.category.label}'.toLowerCase().contains(
                query.toLowerCase(),
              ),
        )
        .toList();
    if (sort != 'Featured') {
      visible.sort(
        (a, b) => sort == 'Price: low to high'
            ? a.cents.compareTo(b.cents)
            : b.cents.compareTo(a.cents),
      );
    }
    final tools = Wrap(
      spacing: 6,
      runSpacing: 5,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Grid view',
          onPressed: () => setState(() => list = false),
          icon: Icon(Icons.grid_view_rounded, color: list ? muted : coral),
        ),
        IconButton(
          tooltip: 'List view',
          onPressed: () => setState(() => list = true),
          icon: Icon(Icons.view_list_outlined, color: list ? coral : muted),
        ),
        IconButton(
          tooltip: 'Cart preview',
          onPressed: () => _cartPreview(context),
          icon: const Icon(Icons.shopping_basket_outlined),
        ),
        DropdownButton<String>(
          value: sort,
          items: [
            for (final value in [
              'Featured',
              'Price: low to high',
              'Price: high to low',
            ])
              DropdownMenuItem(value: value, child: Text(value)),
          ],
          onChanged: (value) => setState(() => sort = value ?? 'Featured'),
          underline: const SizedBox.shrink(),
        ),
      ],
    );
    final filters = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const TitleText('Filter', size: 25),
            TextButton(onPressed: clear, child: const Text('Reset')),
          ],
        ),
        const Divider(color: line),
        Wrap(
          spacing: 5,
          runSpacing: 4,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: category == null,
              onSelected: (_) => setState(() => category = null),
            ),
            for (final item in Category.values)
              ChoiceChip(
                label: Text(item.label),
                selected: category == item,
                onSelected: (value) =>
                    setState(() => category = value ? item : null),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Up to ${store.money((maxPrice * 100).round())}'),
        Slider(
          label: store.money((maxPrice * 100).round()),
          value: maxPrice,
          min: 1,
          max: 15,
          divisions: 28,
          onChanged: (value) => setState(() => maxPrice = value),
        ),
      ],
    );
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TitleText(category?.label ?? 'Products', size: 30),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CapsuleField(
              key: ValueKey(query),
              label: 'Search products',
              value: query,
              icon: Icons.search,
              onSubmit: (value) => setState(() => query = value.trim()),
            ),
            tools,
          ],
        ),
        if (!desktop)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Categories and price'),
            leading: const Icon(Icons.tune),
            children: [filters],
          ),
        const SizedBox(height: 20),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('No products match your search.'),
                TextButton(
                  onPressed: clear,
                  child: const Text('See all products'),
                ),
              ],
            ),
          )
        else
          ProductSection(
            items: visible.take(limit).toList(),
            list: list,
            columns: widget.variant == 2 ? 4 : 3,
          ),
        if (visible.length > limit)
          Align(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Pill('Show more', () => setState(() => limit += 6)),
            ),
          ),
      ],
    );
    return PageFrame(
      children: [
        if (widget.variant == 3)
          const DeliveryHero(variant: 6)
        else if (widget.variant == 2) ...[
          Content(
            top: 20,
            bottom: 22,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 21,
              children: [
                for (final item in Category.values)
                  TextButton(
                    child: Text(item.label),
                    onPressed: () => setState(() => category = item),
                  ),
              ],
            ),
          ),
          const Content(bottom: 10, child: Promotions(shop: true)),
        ] else
          ColoredBox(
            color: lime,
            child: Content(
              top: 22,
              bottom: 22,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Art(
                    'bag',
                    width: desktop ? 208 : 100,
                    height: desktop ? 176 : 106,
                  ),
                  const SizedBox(width: 16),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TitleText('Shop', size: desktop ? 45 : 36),
                        const SizedBox(height: 8),
                        const Text('Fresh groceries, delivered.'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        Content(
          top: 42,
          bottom: 54,
          child: desktop && widget.variant != 2
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 214, child: filters),
                    const SizedBox(width: 28),
                    Expanded(child: main),
                  ],
                )
              : main,
        ),
        if (widget.variant == 3)
          const Content(
            bottom: 45,
            child: Wrap(
              spacing: 32,
              runSpacing: 16,
              alignment: WrapAlignment.spaceAround,
              children: [
                _Service(Icons.headset_mic_outlined, '24 × 7 Service'),
                _Service(
                  Icons.local_shipping_outlined,
                  'Free Standard Shipping',
                ),
                _Service(Icons.credit_card_outlined, 'Online Payment'),
              ],
            ),
          ),
      ],
    );
  }
}

class _Service extends StatelessWidget {
  const _Service(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: coral),
      const SizedBox(width: 8),
      Text(label),
    ],
  );
}

class _MiniCart extends StatelessWidget {
  const _MiniCart();

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const TitleText('Shopping cart', size: 23),
              IconButton(
                onPressed: () => Navigator.pop(context),
                tooltip: 'Close cart preview',
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (store.cart.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('Your cart is empty.'),
            ),
          for (final entry in store.cart.entries)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(9),
                child: Art(
                  '${productById(entry.key)!.asset}.jpg',
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(productById(entry.key)!.name),
              subtitle: Text('Quantity ${entry.value}'),
              trailing: Text(
                store.money(productById(entry.key)!.cents * entry.value),
              ),
            ),
          const Divider(color: line),
          Text('Cart total  ${store.money(store.total)}'),
          const SizedBox(height: 15),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pill(
                'Checkout',
                store.cart.isEmpty
                    ? null
                    : () {
                        Navigator.pop(context);
                        go(context, '/shipping');
                      },
              ),
              Pill('View cart', () {
                Navigator.pop(context);
                go(context, '/cart');
              }, outline: true),
            ],
          ),
        ],
      ),
    );
  }
}

class ProductDetail extends StatefulWidget {
  const ProductDetail({super.key, required this.product});
  final Product product;

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  int quantity = 1;
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final product = widget.product;
    final images = product.id == 'combo1'
        ? ['detail_combo', 'banana', 'lemon', 'pineapple']
        : [product.asset];
    final saved = store.favorites.contains(product.id);
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 630;
        final photos = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: desktop ? 1.13 : 1.8,
                child: Art('${images[selected]}.jpg', fit: BoxFit.cover),
              ),
            ),
            if (images.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 9),
                child: Wrap(
                  spacing: 8,
                  children: [
                    for (var i = 0; i < images.length; i++)
                      Semantics(
                        selected: selected == i,
                        label: 'Product photo ${i + 1}',
                        button: true,
                        child: InkWell(
                          onTap: () => setState(() => selected = i),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: selected == i ? coral : line,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Art(
                                '${images[i]}.jpg',
                                width: 44,
                                height: 40,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
        final copy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    product.category.label,
                    style: const TextStyle(color: muted),
                  ),
                ),
                IconButton(
                  tooltip: saved ? 'Remove from wishlist' : 'Save to wishlist',
                  onPressed: () => store.favorite(product),
                  icon: Icon(
                    saved ? Icons.favorite : Icons.favorite_border,
                    color: coral,
                  ),
                ),
              ],
            ),
            TitleText(product.name, size: 32),
            const SizedBox(height: 11),
            Text(
              '${store.money(product.cents)} · ${product.unit}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              product.description.isEmpty
                  ? 'Freshly selected for your grocery basket.'
                  : product.description,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Quantity(
                  quantity,
                  (delta) => setState(
                    () => quantity = (quantity + delta).clamp(1, 99),
                  ),
                ),
                Pill(
                  'Add to cart',
                  () => addToCart(context, product, quantity),
                ),
              ],
            ),
          ],
        );
        return desktop
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: photos),
                  const SizedBox(width: 28),
                  Expanded(child: copy),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [photos, const SizedBox(height: 12), copy],
              );
      },
    );
  }
}

class WishlistPage extends StatelessWidget {
  const WishlistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final saved = products
        .where((p) => store.favorites.contains(p.id))
        .toList();
    return PageFrame(
      children: [
        ColoredBox(
          color: lime,
          child: Content(
            top: 42,
            bottom: 40,
            child: Row(
              children: [
                Expanded(
                  child: TitleText('Wishlist', size: wide(context) ? 44 : 36),
                ),
                const Icon(
                  Icons.favorite_border_rounded,
                  color: coral,
                  size: 54,
                ),
              ],
            ),
          ),
        ),
        Content(
          top: 55,
          bottom: 60,
          child: saved.isEmpty
              ? Column(
                  children: [
                    const Icon(
                      Icons.favorite_border,
                      size: 54,
                      color: Color(0xffb73c48),
                    ),
                    const SizedBox(height: 20),
                    const TitleText(
                      'Your wishlist is currently empty!',
                      size: 27,
                      color: navy,
                    ),
                    const SizedBox(height: 12),
                    const Text('Save your favorite items here'),
                    const SizedBox(height: 25),
                    Pill('Browse the shop', () => go(context, '/shop')),
                  ],
                )
              : ProductSection(items: saved),
        ),
      ],
    );
  }
}
