import 'package:flutter/material.dart';

import '../core/frame.dart';
import '../core/store.dart';
import '../core/ui.dart';
import 'discovery.dart';

enum Panel { dialog, menu, preferences }

class ScreenOverlay extends StatelessWidget {
  const ScreenOverlay({
    super.key,
    required this.background,
    required this.child,
    this.panel = Panel.dialog,
  });
  final Widget background;
  final Widget child;
  final Panel panel;

  @override
  Widget build(BuildContext context) {
    final desktop = wide(context);
    final dialog = panel == Panel.dialog;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeFocus(child: ExcludeSemantics(child: background)),
        ModalBarrier(
          color: dialog ? const Color(0x61000000) : const Color(0x17000000),
          onDismiss: () => dismiss(context),
          semanticsLabel: 'Close overlay',
        ),
        SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final sideOffset = desktop
                  ? (constraints.maxWidth - contentWidth).clamp(36.0, 500.0) / 2
                  : 16.0;
              final width = switch (panel) {
                Panel.menu => 305.0,
                Panel.preferences => 240.0,
                Panel.dialog => child is SignInCard ? 360.0 : 750.0,
              };
              return Align(
                alignment: switch (panel) {
                  Panel.menu => Alignment.centerLeft,
                  Panel.preferences => Alignment.topRight,
                  Panel.dialog => Alignment.center,
                },
                child: Padding(
                  padding: switch (panel) {
                    Panel.menu => const EdgeInsets.only(right: 44),
                    Panel.preferences => EdgeInsets.only(
                      top: desktop ? 69 : 66,
                      right: sideOffset,
                    ),
                    Panel.dialog => const EdgeInsets.all(16),
                  },
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: width,
                      maxHeight:
                          constraints.maxHeight -
                          (panel == Panel.preferences
                              ? (desktop ? 69 : 66)
                              : dialog
                              ? 32
                              : 0),
                    ),
                    child: Material(
                      color: panel == Panel.menu ? gold : Colors.white,
                      elevation: dialog ? 3 : 7,
                      borderRadius: panel == Panel.menu
                          ? const BorderRadius.horizontal(
                              right: Radius.elliptical(118, 400),
                            )
                          : BorderRadius.circular(dialog ? 28 : 20),
                      clipBehavior: Clip.antiAlias,
                      child: SizedBox(
                        width: width,
                        height: panel == Panel.menu ? double.infinity : null,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Align(
                              alignment: panel == Panel.menu
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(14, 6, 8, 0),
                                child: IconButton(
                                  tooltip: 'Close',
                                  onPressed: () => dismiss(context),
                                  icon: const Icon(Icons.close_rounded),
                                ),
                              ),
                            ),
                            Flexible(
                              child: SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  desktop && dialog ? 32 : 19,
                                  0,
                                  desktop && dialog ? 32 : 19,
                                  25,
                                ),
                                child: child,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class MenuPanel extends StatelessWidget {
  const MenuPanel({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 16, 9, 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Art('logo', width: 114),
        const SizedBox(height: 20),
        for (final (label, route, icon) in [
          ('Home', '/', Icons.home_outlined),
          ('Shop', '/shop', Icons.storefront_outlined),
          ('Delivery', '/landing-2', Icons.local_shipping_outlined),
          ('Recipes', '/recipes', Icons.restaurant_menu),
          ('Wishlist', '/wishlist', Icons.favorite_border),
          ('Account', '/sign-in', Icons.person_outline),
          ('Contact', '/contact', Icons.mail_outline),
          ('Preferences', '/preferences', Icons.tune),
          ('Design layouts', '/layouts', Icons.dashboard_outlined),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            minLeadingWidth: 19,
            leading: Icon(icon, color: ink, size: 19),
            title: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            onTap: () => Navigator.of(context).pushReplacementNamed(route),
          ),
      ],
    ),
  );
}

class PreferencesPanel extends StatelessWidget {
  const PreferencesPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TitleText('Preferences', size: 23),
        const SizedBox(height: 14),
        const Text('Language'),
        DropdownButton<String>(
          value: store.language,
          isExpanded: true,
          items: [
            for (final item in ['English', 'Español', 'Français'])
              DropdownMenuItem(value: item, child: Text(item)),
          ],
          onChanged: (value) {
            if (value != null) store.setLanguage(value);
          },
        ),
        const SizedBox(height: 10),
        const Text('Currency'),
        Wrap(
          spacing: 5,
          children: [
            for (final item in ['USD', 'EUR', 'GBP'])
              ChoiceChip(
                label: Text(item),
                selected: store.currency == item,
                onSelected: (_) => store.setCurrency(item),
              ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Language preference only. Storefront text is in English.',
          style: TextStyle(fontSize: 12, color: muted),
        ),
      ],
    );
  }
}

class NewsletterDialog extends StatelessWidget {
  const NewsletterDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TitleText('Get the latest offers\nand combos!', size: 30),
        const SizedBox(height: 14),
        const Text('Subscribe to our newsletter and stay up to date.'),
        const SizedBox(height: 14),
        CapsuleField(
          label: 'Enter your email',
          keyboardType: TextInputType.emailAddress,
          onSubmit: (email) => subscribe(context, email, close: true),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth >= 520
          ? Row(
              children: [
                const Expanded(child: Art('computer', height: 145)),
                const SizedBox(width: 26),
                Expanded(flex: 2, child: copy),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Art('computer', height: 100),
                const SizedBox(height: 16),
                copy,
              ],
            ),
    );
  }
}

class Banner extends StatelessWidget {
  const Banner(
    this.title, {
    super.key,
    this.copy,
    this.image,
    this.photo = false,
  });
  final String title;
  final String? copy;
  final String? image;
  final bool photo;

  @override
  Widget build(BuildContext context) {
    final desktop = wide(context);
    if (photo) {
      return SizedBox(
        height: desktop ? 205 : 132,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Art(image!, fit: BoxFit.cover),
            const ColoredBox(color: Color(0x69000000)),
            Center(
              child: TitleText(
                title,
                size: desktop ? 44 : 36,
                color: Colors.white,
              ),
            ),
          ],
        ),
      );
    }
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: lime,
        borderRadius: BorderRadius.vertical(
          bottom: Radius.elliptical(1000, 50),
        ),
      ),
      child: Content(
        top: 20,
        bottom: 32,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: desktop ? 70 : 0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleText(title, size: desktop ? 45 : 34),
                    if (copy != null) ...[
                      const SizedBox(height: 9),
                      Text(copy!, style: const TextStyle(height: 1.45)),
                    ],
                  ],
                ),
              ),
              if (image != null)
                Art(
                  image!,
                  width: desktop ? 320 : 117,
                  height: desktop ? 195 : 106,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SignInPage extends StatelessWidget {
  const SignInPage({super.key, this.register = false});
  final bool register;

  @override
  Widget build(BuildContext context) => PageFrame(
    children: [
      Banner(
        register ? 'Create account' : 'Sign in',
        image: 'photo_signin.jpg',
        photo: true,
      ),
      Content(
        top: 35,
        bottom: 57,
        child: Align(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: SignInCard(inline: true, register: register),
          ),
        ),
      ),
    ],
  );
}

class SignInCard extends StatefulWidget {
  const SignInCard({super.key, this.inline = false, this.register = false});
  final bool inline;
  final bool register;

  @override
  State<SignInCard> createState() => _SignInCardState();
}

class _SignInCardState extends State<SignInCard> {
  final form = GlobalKey<FormState>();
  bool remember = false;
  bool hidden = true;
  String email = '';

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    if (store.account != null) {
      return Column(
        children: [
          const Icon(Icons.account_circle_outlined, color: coral, size: 48),
          const SizedBox(height: 12),
          const TitleText('Your account', size: 26),
          const SizedBox(height: 8),
          Text(store.account!),
          const SizedBox(height: 17),
          Pill('Sign out', () => store.signIn(null), outline: true),
        ],
      );
    }
    return Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.inline) ...[
            const Center(
              child: TitleText('Log in', size: 26, color: Color(0xffb73544)),
            ),
            const SizedBox(height: 8),
            const Text(
              'Sign in to your local Froots account.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
            const SizedBox(height: 9),
          ],
          if (widget.register)
            TextFormField(
              decoration: const InputDecoration(labelText: 'Name'),
              validator: requiredValue,
              textInputAction: TextInputAction.next,
            ),
          TextFormField(
            initialValue: store.rememberedEmail,
            onSaved: (value) => email = value!.trim(),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'User name / email'),
            validator: emailError,
          ),
          const SizedBox(height: 8),
          TextFormField(
            obscureText: hidden,
            decoration: InputDecoration(
              labelText: 'Password',
              suffixIcon: IconButton(
                tooltip: hidden ? 'Show password' : 'Hide password',
                onPressed: () => setState(() => hidden = !hidden),
                icon: Icon(
                  hidden
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
              ),
            ),
            validator: (value) => (value ?? '').trim().length >= 6
                ? null
                : 'Use at least six characters',
          ),
          if (!widget.register)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                InkWell(
                  onTap: () => setState(() => remember = !remember),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: remember,
                        onChanged: (value) =>
                            setState(() => remember = value ?? false),
                      ),
                      const Text('Remember email'),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => notice(
                    context,
                    'Password recovery requires a connected account service.',
                  ),
                  child: const Text('Forgot password?'),
                ),
              ],
            ),
          const SizedBox(height: 12),
          Align(
            child: Pill(widget.register ? 'Create account' : 'Sign in', () {
              if (!form.currentState!.validate()) return;
              form.currentState!.save();
              store.rememberedEmail = remember ? email : null;
              store.signIn(email);
              if (!widget.inline) dismiss(context);
              notice(context, 'Signed in for this demo session.');
            }),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () =>
                go(context, widget.register ? '/sign-in' : '/register'),
            child: Text(
              widget.register
                  ? 'Already registered? Sign in'
                  : 'No account? Register now',
            ),
          ),
        ],
      ),
    );
  }
}

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final contact = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TitleText('Contact details', size: 25),
        const SizedBox(height: 13),
        const SelectableText(
          '09-8463-862\nhelp@froots.com',
          style: TextStyle(fontWeight: FontWeight.w600, height: 1.65),
        ),
      ],
    );
    final fields = Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            decoration: const InputDecoration(labelText: 'Name'),
            textInputAction: TextInputAction.next,
            validator: requiredValue,
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Email'),
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            validator: emailError,
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Phone (optional)'),
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          TextFormField(
            decoration: const InputDecoration(labelText: 'Message'),
            minLines: 2,
            maxLines: 4,
            validator: requiredValue,
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerRight,
            child: Pill('Send!', () {
              if (!form.currentState!.validate()) return;
              form.currentState!.reset();
              notice(
                context,
                'Message validated for this demo. No email was sent.',
              );
            }),
          ),
        ],
      ),
    );
    return PageFrame(
      headerColor: lime,
      children: [
        const Banner(
          'Contact Us',
          copy:
              'Questions about produce, delivery or your order? Get in touch.',
          image: 'mail',
        ),
        Content(
          top: 40,
          bottom: 65,
          child: wide(context)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: contact),
                    Expanded(flex: 2, child: fields),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [contact, const SizedBox(height: 15), fields],
                ),
        ),
      ],
    );
  }
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  @override
  Widget build(BuildContext context) => const PageFrame(
    headerColor: lime,
    children: [
      Banner('Frequently asked questions', image: 'computer'),
      Content(
        top: 24,
        bottom: 43,
        child: Column(
          children: [
            ExpansionTile(
              title: Text('How does delivery work?'),
              children: [
                ListTile(
                  title: Text(
                    'Enter a five-digit ZIP code and choose standard or express shipping at checkout.',
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text('How do I use a coupon?'),
              children: [
                ListTile(
                  title: Text(
                    'Enter FROOTS10 on the cart summary to apply a demo discount.',
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: Text('Will I be charged?'),
              children: [
                ListTile(
                  title: Text(
                    'Froots demonstrates a checkout with a test card. No payment is taken.',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class RecipesPage extends StatelessWidget {
  const RecipesPage({super.key});

  @override
  Widget build(BuildContext context) => PageFrame(
    headerColor: lime,
    children: [
      const Banner(
        'Fresh from the kitchen',
        copy: 'Simple ideas for the ingredients in your basket.',
        image: 'recipes',
      ),
      Content(
        top: 30,
        bottom: 55,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TitleText('Fruit breakfast bowl', size: 28),
            const SizedBox(height: 12),
            const Text(
              'Slice banana, add berries and a spoonful of yogurt, and finish with a squeeze of lemon.',
            ),
            const SizedBox(height: 17),
            Pill(
              'Shop fruit',
              () => go(context, shopRoute(category: Category.fruits)),
            ),
          ],
        ),
      ),
    ],
  );
}

class LayoutsPage extends StatelessWidget {
  const LayoutsPage({super.key});

  static const sections = {
    'Landing pages and heroes': [
      ('Bestsellers & combos', '/'),
      ('Delivery & categories', '/landing-2'),
      ('Delivery & newsletter', '/landing-3'),
      ('Cooking & ordering', '/landing-4'),
      ('Illustrated hero', '/hero'),
      ('Photo hero', '/hero-photo'),
    ],
    'Shopping': [
      ('Shop with filters', '/shop'),
      ('Shop with promotions', '/shop-2'),
      ('Shop with delivery hero', '/shop-3'),
      ('Product detail', '/product?id=combo1'),
      ('Classic cart', '/cart-classic'),
      ('Cart with summary', '/cart'),
      ('Shipping', '/shipping'),
      ('Payment', '/payment'),
      ('Wishlist', '/wishlist'),
    ],
    'Account and states': [
      ('Contact', '/contact'),
      ('Sign-in page', '/sign-in'),
      ('Sign-in dialog', '/sign-in-dialog'),
      ('Menu open', '/menu'),
      ('Preferences open', '/preferences'),
      ('Newsletter dialog', '/newsletter'),
    ],
  };

  @override
  Widget build(BuildContext context) => PageFrame(
    headerColor: lime,
    children: [
      const Banner('Design layouts'),
      Content(
        top: 22,
        bottom: 34,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final section in sections.entries) ...[
              TitleText(section.key, size: 24),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (label, route) in section.value)
                    ActionChip(
                      label: Text(label),
                      onPressed: () => go(context, route),
                    ),
                ],
              ),
              const SizedBox(height: 26),
            ],
          ],
        ),
      ),
    ],
  );
}
