import 'package:flutter/material.dart';

enum Category {
  fruits('Fruits', 'fruit'),
  vegetables('Vegetables', 'veggies'),
  flours('Flours', 'flour'),
  grains('Grains', 'grains'),
  spices('Spices', 'spices'),
  oils('Oils', 'oil'),
  combos('Combos', 'fruit');

  const Category(this.label, this.icon);
  final String label;
  final String icon;
}

class Product {
  const Product(
    this.id,
    this.name,
    this.category,
    this.unit,
    this.cents, {
    this.image,
    this.description = '',
  });

  final String id;
  final String name;
  final Category category;
  final String unit;
  final int cents;
  final String? image;
  final String description;

  String get asset => image ?? id;
}

const products = [
  Product(
    'berries',
    'Berries',
    Category.fruits,
    '1 pack',
    500,
    description: 'A bright mix of berries, perfect for breakfast or dessert.',
  ),
  Product(
    'pomegranate',
    'Pomegranate',
    Category.fruits,
    '2 units',
    300,
    description: 'Ruby-red seeds with a fresh, sweet-tart crunch.',
  ),
  Product(
    'banana',
    'Banana',
    Category.fruits,
    '6 units',
    500,
    description: 'Naturally sweet bananas for a quick snack or a smoothie.',
  ),
  Product('pineapple', 'Pineapple', Category.fruits, '1 unit', 300),
  Product('lemon', 'Lemon', Category.fruits, '6 units', 120),
  Product('coffee', 'Coffee', Category.grains, '500 g', 800),
  Product(
    'lentils',
    'Red Lentils',
    Category.grains,
    '500 g',
    420,
    image: 'promo_grains',
  ),
  Product(
    'olive-oil',
    'Olive Oil',
    Category.oils,
    '250 ml',
    750,
    image: 'promo3',
  ),
  Product(
    'combo1',
    'Combo 1',
    Category.combos,
    'All veggies',
    800,
    description:
        'A seasonal selection of vegetables for easy, colourful meals.',
  ),
  Product(
    'combo2',
    'Combo 2',
    Category.combos,
    'All fruits',
    850,
    description: 'Grapefruit, oranges, pears, melon and apples.',
  ),
  Product(
    'combo3',
    'Combo 3',
    Category.combos,
    'Mixed',
    1000,
    description: 'A mixed grocery box with fruit and vegetables.',
  ),
];

Product? productById(String id) =>
    products.where((p) => p.id == id).firstOrNull;

class Shipping {
  const Shipping(this.name, this.address, this.city, this.zip, this.express);

  final String name;
  final String address;
  final String city;
  final String zip;
  final bool express;
}

class Store extends ChangeNotifier {
  Store({this.preview = false}) {
    if (preview) {
      cart.addAll({'lemon': 2, 'banana': 1, 'coffee': 1});
      shipping = const Shipping(
        'Emma Jones',
        '497 Evergreen Rd. Roseville',
        'New York',
        '10020',
        false,
      );
    }
  }

  final Map<String, int> cart = {};
  final Set<String> favorites = {};
  final bool preview;
  Shipping? shipping;
  Shipping? savedShipping;
  String? account;
  String? rememberedEmail;
  String currency = 'USD';
  String language = 'English';
  bool discounted = false;

  int get count => cart.values.fold(0, (a, b) => a + b);
  int get subtotal => cart.entries.fold(
    0,
    (sum, e) => sum + productById(e.key)!.cents * e.value,
  );
  int get discount => discounted ? (subtotal * 0.1).round() : 0;
  int get tax => ((subtotal - discount) * 0.28).round();
  int get delivery => subtotal > 0 && shipping?.express == true ? 499 : 0;
  int get total => subtotal - discount + tax + delivery;

  String money(int cents) {
    final (symbol, rate) = switch (currency) {
      'EUR' => ('€', 0.92),
      'GBP' => ('£', 0.80),
      _ => (r'$', 1.0),
    };
    return '$symbol${(cents * rate / 100).toStringAsFixed(2)}';
  }

  void add(Product product, [int delta = 1]) {
    final quantity = (cart[product.id] ?? 0) + delta;
    if (quantity > 0) {
      cart[product.id] = quantity;
    } else {
      cart.remove(product.id);
    }
    if (cart.isEmpty) discounted = false;
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    discounted = false;
    notifyListeners();
  }

  void placeOrder() {
    shipping = null;
    clearCart();
  }

  void favorite(Product product) {
    if (!favorites.remove(product.id)) favorites.add(product.id);
    notifyListeners();
  }

  bool applyPromo(String code) {
    if (cart.isEmpty || code.trim().toUpperCase() != 'FROOTS10') return false;
    discounted = true;
    notifyListeners();
    return true;
  }

  void setCurrency(String value) {
    currency = value;
    notifyListeners();
  }

  void setLanguage(String value) {
    language = value;
    notifyListeners();
  }

  void signIn(String? email) {
    account = email;
    notifyListeners();
  }
}

class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child})
    : super(notifier: store);

  static Store of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
