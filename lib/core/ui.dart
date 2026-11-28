import 'package:flutter/material.dart';

import 'store.dart';

const coral = Color(0xffff6469);
const ink = Color(0xff171717);
const navy = Color(0xff100174);
const lime = Color(0xfff7ffde);
const pink = Color(0xfffed9db);
const gold = Color(0xfffdce51);
const mist = Color(0xfff3f3f3);
const line = Color(0xffe2e2e2);
const muted = Color(0xff686868);
const contentWidth = 1010.0;

bool wide(BuildContext context) => MediaQuery.sizeOf(context).width >= 780;

void go(BuildContext context, String route) {
  Navigator.of(context).pushNamed(route);
}

void dismiss(BuildContext context) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop();
  } else {
    navigator.pushReplacementNamed('/');
  }
}

String shopRoute({String term = '', Category? category}) => Uri(
  path: '/shop',
  queryParameters: {
    if (term.trim().isNotEmpty) 'q': term.trim(),
    if (category != null) 'category': category.name,
  },
).toString();

void notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String? requiredValue(String? value) =>
    (value ?? '').trim().isEmpty ? 'Required' : null;

String? emailError(String? value) =>
    RegExp(r'^[^@s]+@[^@s]+.[^@s]+$').hasMatch((value ?? '').trim())
    ? null
    : 'Enter a valid email';

TextStyle heading(double size, {Color color = ink}) => TextStyle(
  fontFamily: 'Josefin Sans',
  fontSize: size,
  fontWeight: FontWeight.w600,
  color: color,
  height: 1.1,
);

class TitleText extends StatelessWidget {
  const TitleText(this.text, {super.key, this.size = 32, this.color = ink});

  final String text;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: heading(size, color: color));
}

class Content extends StatelessWidget {
  const Content({
    super.key,
    required this.child,
    this.top = 0,
    this.bottom = 0,
  });
  final Widget child;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(left: 20, right: 20, top: top, bottom: bottom),
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: contentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class Art extends StatelessWidget {
  const Art(
    this.name, {
    super.key,
    this.fit = BoxFit.contain,
    this.color,
    this.width,
    this.height,
  });
  final String name;
  final BoxFit fit;
  final Color? color;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/pixso/${name.contains('.') ? name : '$name.png'}',
    width: width,
    height: height,
    fit: fit,
    color: color,
    excludeFromSemantics: true,
  );
}

class Pill extends StatelessWidget {
  const Pill(
    this.label,
    this.onPressed, {
    super.key,
    this.outline = false,
    this.background = coral,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outline;
  final Color background;

  @override
  Widget build(BuildContext context) {
    if (outline) {
      return OutlinedButton(onPressed: onPressed, child: Text(label));
    }
    return FilledButton(
      style: background == coral
          ? null
          : FilledButton.styleFrom(
              backgroundColor: background,
              foregroundColor: ink,
            ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}

class CapsuleField extends StatefulWidget {
  const CapsuleField({
    super.key,
    required this.label,
    required this.onSubmit,
    this.icon,
    this.value = '',
    this.color = mist,
    this.keyboardType,
  });
  final String label;
  final ValueChanged<String> onSubmit;
  final IconData? icon;
  final String value;
  final Color color;
  final TextInputType? keyboardType;

  @override
  State<CapsuleField> createState() => _CapsuleFieldState();
}

class _CapsuleFieldState extends State<CapsuleField> {
  static const pillBorder = OutlineInputBorder(
    borderSide: BorderSide.none,
    borderRadius: BorderRadius.all(Radius.circular(30)),
  );

  late final TextEditingController controller = TextEditingController(
    text: widget.value,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 325),
    child: TextField(
      controller: controller,
      keyboardType: widget.keyboardType,
      textInputAction: TextInputAction.go,
      onSubmitted: widget.onSubmit,
      decoration: InputDecoration(
        hintText: widget.label,
        hintStyle: const TextStyle(color: muted, fontSize: 15),
        isDense: true,
        filled: true,
        fillColor: widget.color,
        enabledBorder: pillBorder,
        focusedBorder: pillBorder.copyWith(
          borderSide: const BorderSide(color: coral),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        prefixIcon: widget.icon == null
            ? null
            : Icon(widget.icon, color: coral),
        suffixIcon: Padding(
          padding: const EdgeInsets.all(5),
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: coral,
              foregroundColor: Colors.white,
              minimumSize: const Size.square(36),
              padding: EdgeInsets.zero,
            ),
            tooltip: 'Submit ${widget.label}',
            onPressed: () => widget.onSubmit(controller.text),
            icon: const Text(
              'GO!',
              style: TextStyle(fontSize: 11, color: Colors.white),
            ),
          ),
        ),
      ),
    ),
  );
}

class Quantity extends StatelessWidget {
  const Quantity(this.quantity, this.onChange, {super.key});

  final int quantity;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: 'Decrease quantity',
        onPressed: () => onChange(-1),
        icon: const Icon(Icons.remove),
      ),
      Text('$quantity'),
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: 'Increase quantity',
        onPressed: () => onChange(1),
        icon: const Icon(Icons.add),
      ),
    ],
  );
}
