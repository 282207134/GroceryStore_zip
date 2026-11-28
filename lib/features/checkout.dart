import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/frame.dart';
import '../core/store.dart';
import '../core/ui.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key, this.classic = false});
  final bool classic;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final desktop = wide(context);
    final cart = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!classic) ...[
          const _BackToStore(),
          TitleText('Shopping Cart', size: desktop ? 44 : 36),
          const SizedBox(height: 25),
        ],
        if (store.cart.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.shopping_basket_outlined,
                  size: 43,
                  color: coral,
                ),
                const SizedBox(height: 14),
                const Text('Your cart is empty.'),
                const SizedBox(height: 16),
                Pill('Browse the shop', () => go(context, '/shop')),
              ],
            ),
          )
        else ...[
          const _CartTable(),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 9,
            children: [
              Pill(
                'Continue shopping',
                () => go(context, '/shop'),
                outline: true,
              ),
              TextButton(
                onPressed: store.clearCart,
                child: const Text('Clear shopping cart'),
              ),
            ],
          ),
        ],
      ],
    );
    final summary = _Summary(
      title: 'Summary',
      promo: true,
      action: Pill(
        'Continue to checkout',
        store.cart.isEmpty ? null : () => go(context, '/shipping'),
      ),
    );
    return PageFrame(
      centered: !classic,
      headerColor: classic ? lime : Colors.white,
      footer: classic,
      children: [
        if (classic)
          ColoredBox(
            color: lime,
            child: Content(
              top: 27,
              bottom: 35,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Flexible(
                    child: TitleText('Shopping cart', size: desktop ? 44 : 35),
                  ),
                  const SizedBox(width: 18),
                  Art(
                    'bag',
                    width: desktop ? 205 : 106,
                    height: desktop ? 205 : 110,
                  ),
                ],
              ),
            ),
          ),
        Content(
          top: classic ? 54 : 20,
          bottom: 55,
          child: desktop && !classic
              ? _Split(body: cart, summary: summary)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    cart,
                    const SizedBox(height: 24),
                    Align(alignment: Alignment.centerRight, child: summary),
                  ],
                ),
        ),
      ],
    );
  }
}

class _BackToStore extends StatelessWidget {
  const _BackToStore();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => go(context, '/shop'),
      icon: const Icon(Icons.arrow_back, size: 18),
      label: const Text('Back to store'),
    ),
  );
}

class _Split extends StatelessWidget {
  const _Split({required this.body, required this.summary});
  final Widget body;
  final Widget summary;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 740) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 6, child: body),
            const SizedBox(width: 35),
            Expanded(flex: 4, child: summary),
          ],
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [body, const SizedBox(height: 24), summary],
      );
    },
  );
}

class _CartTable extends StatelessWidget {
  const _CartTable();

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final table = constraints.maxWidth >= 525;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (table)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text('Product', style: TextStyle(color: muted)),
                    ),
                    Expanded(
                      child: Text('Unit price', style: TextStyle(color: muted)),
                    ),
                    SizedBox(
                      width: 114,
                      child: Text('Quantity', style: TextStyle(color: muted)),
                    ),
                    Expanded(
                      child: Text('Total', style: TextStyle(color: muted)),
                    ),
                    SizedBox(width: 42),
                  ],
                ),
              ),
            const Divider(height: 1, color: line),
            for (final entry in store.cart.entries) ...[
              _CartRow(productById(entry.key)!, entry.value, table: table),
              const Divider(height: 1, color: line),
            ],
          ],
        );
      },
    );
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow(this.product, this.count, {required this.table});
  final Product product;
  final int count;
  final bool table;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final money = store.money(product.cents * count);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.category.label,
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text(product.unit, style: const TextStyle(color: muted, fontSize: 12)),
      ],
    );
    final photo = ClipRRect(
      borderRadius: BorderRadius.circular(13),
      child: Art(
        '${product.asset}.jpg',
        width: table ? 65 : 58,
        height: table ? 65 : 58,
        fit: BoxFit.cover,
      ),
    );
    final quantity = Quantity(count, (delta) => store.add(product, delta));
    final remove = IconButton(
      tooltip: 'Remove ${product.name}',
      onPressed: () => store.add(product, -count),
      icon: const Icon(Icons.close, color: muted, size: 19),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: table
          ? Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      photo,
                      const SizedBox(width: 10),
                      Flexible(child: text),
                    ],
                  ),
                ),
                Expanded(child: Text(store.money(product.cents))),
                SizedBox(width: 114, child: quantity),
                Expanded(child: Text(money)),
                SizedBox(width: 42, child: remove),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                photo,
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [text, Text(money)],
                  ),
                ),
                quantity,
                remove,
              ],
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.title,
    this.items = false,
    this.promo = false,
    this.action,
  });
  final String title;
  final bool items;
  final bool promo;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    Widget lineItem(String label, String value, {bool strong = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: strong ? const Color(0xffb43143) : ink,
                    fontSize: strong ? 17 : 14,
                    fontWeight: strong ? FontWeight.w700 : null,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(fontWeight: strong ? FontWeight.w700 : null),
              ),
            ],
          ),
        );
    return Container(
      constraints: const BoxConstraints(maxWidth: 445),
      padding: EdgeInsets.all(wide(context) ? 29 : 20),
      decoration: BoxDecoration(
        color: lime,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TitleText(title, size: 26),
          const SizedBox(height: 17),
          if (items) ...[
            for (final entry in store.cart.entries)
              lineItem(
                '${productById(entry.key)!.name} × ${entry.value}',
                store.money(productById(entry.key)!.cents * entry.value),
              ),
            const Divider(color: line),
          ],
          lineItem('Subtotal', store.money(store.subtotal)),
          if (store.discount > 0)
            lineItem('Discount (10%)', '−${store.money(store.discount)}'),
          lineItem('Tax', store.money(store.tax)),
          if (items)
            lineItem(
              'Shipping',
              store.delivery == 0 ? 'Free' : store.money(store.delivery),
            ),
          if (promo) ...[
            const SizedBox(height: 14),
            CapsuleField(
              label: 'Enter coupon code',
              color: Colors.white,
              onSubmit: (value) => notice(
                context,
                store.applyPromo(value) ? '10% discount applied.' : 'No coupon applied. Try FROOTS10 with items in your cart.',
              ),
            ),
          ],
          const SizedBox(height: 11),
          const Divider(color: line),
          lineItem('Total', store.money(store.total), strong: true),
          if (action != null) ...[const SizedBox(height: 17), action!],
        ],
      ),
    );
  }
}

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, this.payment = false});
  final bool payment;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const testCard = '4242 4242 4242 4242';
  final form = GlobalKey<FormState>();
  late final List<TextEditingController> shipping;
  late final TextEditingController card;
  late final TextEditingController expiry;
  late final TextEditingController cvv;
  late final TextEditingController billingZip;
  late bool express;
  bool keepShipping = false;
  bool initialized = false;
  String country = 'United States';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    final store = StoreScope.of(context);
    final saved = store.shipping ?? store.savedShipping;
    shipping = [
      saved?.name,
      saved?.address,
      saved?.city,
      saved?.zip,
    ].map((text) => TextEditingController(text: text)).toList();
    card = TextEditingController(text: store.preview ? testCard : null);
    expiry = TextEditingController(text: store.preview ? '12/30' : null);
    cvv = TextEditingController(text: store.preview ? '123' : null);
    billingZip = TextEditingController(text: saved?.zip);
    express = saved?.express ?? false;
    initialized = true;
  }

  @override
  void dispose() {
    for (final controller in [...shipping, card, expiry, cvv, billingZip]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? zipError(String? value) =>
      RegExp(r'^\d{5}$').hasMatch((value ?? '').trim())
      ? null
      : 'Enter a five-digit ZIP code';

  void next() {
    if (!form.currentState!.validate()) return;
    final store = StoreScope.of(context);
    if (!widget.payment) {
      final values = shipping
          .map((controller) => controller.text.trim())
          .toList();
      store.shipping = Shipping(
        values[0],
        values[1],
        values[2],
        values[3],
        express,
      );
      if (keepShipping) store.savedShipping = store.shipping;
      go(context, '/payment');
      return;
    }
    if (store.count == 0 || store.shipping == null) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, color: coral, size: 42),
        title: const Text('Demo order confirmed'),
        content: const Text(
          'Your order was recorded for this demo. No payment was taken.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              store.placeOrder();
              Navigator.of(dialogContext)
                  .pushNamedAndRemoveUntil('/', (_) => false);
            },
            child: const Text('Back to store'),
          ),
        ],
      ),
    );
  }

  InputDecoration field(String label) => InputDecoration(labelText: label);

  Widget shippingForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const TitleText('1. Shipping', size: 25),
      for (final (index, label) in [
        'Name',
        'Address',
        'City',
        'Zip Code',
      ].indexed)
        Padding(
          padding: const EdgeInsets.only(top: 9),
          child: TextFormField(
            controller: shipping[index],
            decoration: field(label),
            keyboardType: index == 3 ? TextInputType.number : null,
            textInputAction: TextInputAction.next,
            validator: index == 3 ? zipError : requiredValue,
          ),
        ),
      const SizedBox(height: 9),
      DropdownButtonFormField<bool>(
        initialValue: express,
        decoration: field('Shipping method'),
        items: const [
          DropdownMenuItem(value: false, child: Text('Standard shipping')),
          DropdownMenuItem(value: true, child: Text('Express shipping')),
        ],
        onChanged: (value) => setState(() => express = value ?? false),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: keepShipping,
        title: const Text('Keep shipping details for this session'),
        onChanged: (value) => setState(() => keepShipping = value ?? false),
      ),
    ],
  );

  Widget paymentForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const TitleText('2. Enter payment details', size: 25),
      const SizedBox(height: 11),
      const Text('Demo checkout. Use the test card below.'),
      TextButton.icon(
        icon: const Icon(Icons.credit_card),
        label: const Text('Use test card'),
        onPressed: () {
          card.text = testCard;
          expiry.text = '12/30';
          cvv.text = '123';
        },
      ),
      TextFormField(
        controller: card,
        decoration: field('Card Number'),
        keyboardType: TextInputType.number,
        maxLength: 19,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d ]'))],
        validator: (value) =>
            (value ?? '').replaceAll(' ', '') == '4242424242424242'
            ? null
            : 'Use the provided test card number',
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: expiry,
              decoration: field('Expiry Date'),
              keyboardType: TextInputType.datetime,
              validator: (value) =>
                  RegExp(r'^(0[1-9]|1[0-2])/\d{2}$')
                      .hasMatch((value ?? '').trim())
                  ? null
                  : 'Use MM/YY',
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: TextFormField(
              controller: cvv,
              decoration: field('CVV'),
              keyboardType: TextInputType.number,
              obscureText: true,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) =>
                  (value ?? '').length == 3 ? null : 'Enter three digits',
            ),
          ),
        ],
      ),
      const SizedBox(height: 9),
      DropdownButtonFormField<String>(
        initialValue: country,
        decoration: field('Country'),
        items: [
          for (final item in ['United States', 'Canada', 'United Kingdom'])
            DropdownMenuItem(value: item, child: Text(item)),
        ],
        onChanged: (value) =>
            setState(() => country = value ?? 'United States'),
      ),
      TextFormField(
        controller: billingZip,
        decoration: field('Billing ZIP'),
        keyboardType: TextInputType.number,
        validator: zipError,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final available =
        store.cart.isNotEmpty && (!widget.payment || store.shipping != null);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _BackToStore(),
        TitleText('You’re almost there', size: wide(context) ? 44 : 35),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          children: [
            ChoiceChip(
              label: const Text('Step 1 · Shipping'),
              selected: !widget.payment,
              onSelected: widget.payment ? (_) => dismiss(context) : null,
            ),
            ChoiceChip(
              label: const Text('Step 2 · Payment'),
              selected: widget.payment,
              onSelected: widget.payment ? (_) {} : null,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const Divider(color: line),
        const SizedBox(height: 20),
        if (available)
          Form(
            key: form,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 457),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.payment) paymentForm() else shippingForm(),
                  const SizedBox(height: 20),
                  Pill(widget.payment ? 'Confirm' : 'Continue', next),
                ],
              ),
            ),
          )
        else ...[
          Text(
            store.cart.isEmpty
                ? 'Add items to your cart before checking out.'
                : 'Enter your shipping details to continue.',
          ),
          const SizedBox(height: 12),
          Pill(
            store.cart.isEmpty ? 'Browse the shop' : 'Shipping details',
            () => go(context, store.cart.isEmpty ? '/shop' : '/shipping'),
          ),
        ],
      ],
    );
    return PageFrame(
      centered: true,
      footer: false,
      children: [
        Content(
          top: 19,
          bottom: 45,
          child: _Split(
            body: body,
            summary: const _Summary(title: 'Order summary', items: true),
          ),
        ),
      ],
    );
  }
}
