import 'package:flutter/material.dart';

import '../core/store.dart';
import '../core/ui.dart';

void addToCart(BuildContext context, Product product, [int count = 1]) {
  StoreScope.of(context).add(product, count);
  notice(context, '${product.name} added to your cart.');
}

class ProductSection extends StatelessWidget {
  const ProductSection({
    super.key,
    required this.items,
    this.title,
    this.columns = 4,
    this.list = false,
  });
  final List<Product> items;
  final String? title;
  final int columns;
  final bool list;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (title != null) ...[
        TitleText(title!, size: 32),
        const SizedBox(height: 19),
      ],
      LayoutBuilder(
        builder: (context, constraints) {
          final count = list || constraints.maxWidth < 300
              ? 1
              : (constraints.maxWidth < 665 ? 2 : columns);
          final gap = count == 1 ? 0.0 : 14.0;
          final width = (constraints.maxWidth - (count - 1) * gap) / count;
          return Wrap(
            spacing: gap,
            runSpacing: 16,
            children: [
              for (final item in items)
                SizedBox(
                  width: width,
                  child: ProductCard(item, list: list),
                ),
            ],
          );
        },
      ),
    ],
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard(this.product, {super.key, this.list = false});
  final Product product;
  final bool list;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final saved = store.favorites.contains(product.id);
    final detail = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => go(context, '/product?id=${product.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.category.label,
                style: const TextStyle(fontSize: 11, color: muted),
              ),
              const SizedBox(height: 3),
              Wrap(
                spacing: 8,
                runSpacing: 3,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    store.money(product.cents),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                product.unit,
                style: const TextStyle(fontSize: 12, color: muted),
              ),
            ],
          ),
        ),
      ),
    );
    final photo = Stack(
      fit: StackFit.expand,
      children: [
        Art('${product.asset}.jpg', fit: BoxFit.cover),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => go(context, '/product?id=${product.id}'),
            child: Semantics(label: 'View ${product.name}', button: true),
          ),
        ),
        Positioned(
          top: 5,
          right: 5,
          child: IconButton.filledTonal(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: .94),
              minimumSize: const Size.square(38),
              padding: EdgeInsets.zero,
            ),
            tooltip: saved
                ? 'Remove ${product.name} from wishlist'
                : 'Save ${product.name}',
            onPressed: () => store.favorite(product),
            icon: Icon(
              saved ? Icons.favorite : Icons.favorite_border,
              size: 19,
              color: saved ? const Color(0xffba3442) : ink,
            ),
          ),
        ),
        if (!list)
          Positioned(
            left: 2,
            right: 2,
            bottom: 6,
            child: Center(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(90, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: const TextStyle(fontSize: 13),
                ),
                onPressed: () => addToCart(context, product),
                child: const Text('Add to cart'),
              ),
            ),
          ),
      ],
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: const Color(0xfffafafa),
        child: list
            ? Row(
                children: [
                  SizedBox(width: 94, height: 94, child: photo),
                  Expanded(child: detail),
                  IconButton(
                    tooltip: 'Add ${product.name} to cart',
                    onPressed: () => addToCart(context, product),
                    icon: const Icon(Icons.add_shopping_cart, color: coral),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(aspectRatio: 1.36, child: photo),
                  detail,
                ],
              ),
      ),
    );
  }
}
