import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'data/products.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadRemoteProducts();
  runApp(const DarvaApp());
}

// ---------------------------------------------------------------------------
// Cart model
// ---------------------------------------------------------------------------
class CartItem {
  final Product product;
  final String size;
  final String message;
  int qty;

  CartItem({
    required this.product,
    required this.size,
    required this.message,
    this.qty = 1,
  });
}

// ---------------------------------------------------------------------------
// App root — holds the cart and passes it down to the screens.
// ---------------------------------------------------------------------------
class DarvaApp extends StatefulWidget {
  const DarvaApp({super.key});

  @override
  State<DarvaApp> createState() => _DarvaAppState();
}

class _DarvaAppState extends State<DarvaApp> {
  final List<CartItem> _cart = [];

  void _addToCart(CartItem item) {
    setState(() {
      final existing = _cart.where(
        (c) =>
            c.product.id == item.product.id &&
            c.size == item.size &&
            c.message == item.message,
      );
      if (existing.isNotEmpty) {
        existing.first.qty += item.qty;
      } else {
        _cart.add(item);
      }
    });
  }

  void _changeQty(CartItem item, int delta) {
    setState(() {
      item.qty += delta;
      if (item.qty <= 0) _cart.remove(item);
    });
  }

  void _clearCart() => setState(_cart.clear);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'دارفا',
      debugShowCheckedModeBanner: false,
      theme: darvaTheme(),
      // Arabic RTL everywhere.
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: HomeShell(
        cart: _cart,
        onAddToCart: _addToCart,
        onChangeQty: _changeQty,
        onClearCart: _clearCart,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shell with the bottom tab bar: الرئيسية / المنيو / السلة / الولاء / حسابي
// ---------------------------------------------------------------------------
class HomeShell extends StatefulWidget {
  final List<CartItem> cart;
  final void Function(CartItem) onAddToCart;
  final void Function(CartItem, int) onChangeQty;
  final VoidCallback onClearCart;

  const HomeShell({
    super.key,
    required this.cart,
    required this.onAddToCart,
    required this.onChangeQty,
    required this.onClearCart,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  int get _cartCount => widget.cart.fold(0, (sum, c) => sum + c.qty);

  void _openProduct(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ProductPage(product: product, onAddToCart: widget.onAddToCart),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onProduct: _openProduct,
        onSeeMenu: () => setState(() => _tab = 1),
        onCustomCake: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CustomCakePage(onAddToCart: widget.onAddToCart),
          ),
        ),
      ),
      MenuPage(onProduct: _openProduct),
      CartPage(
        cart: widget.cart,
        onChangeQty: widget.onChangeQty,
        onClearCart: widget.onClearCart,
      ),
      const LoyaltyPage(),
      const AccountPage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          const NavigationDestination(
            icon: Icon(Icons.cake_outlined),
            selectedIcon: Icon(Icons.cake),
            label: 'المنيو',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: _cartCount > 0,
              label: Text('$_cartCount'),
              child: const Icon(Icons.shopping_bag_outlined),
            ),
            selectedIcon: const Icon(Icons.shopping_bag),
            label: 'السلة',
          ),
          const NavigationDestination(
            icon: Icon(Icons.star_outline),
            selectedIcon: Icon(Icons.star),
            label: 'الولاء',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE8DFF0)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    product.img,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: DarvaColors.lilac,
                      child: const Icon(
                        Icons.cake,
                        size: 48,
                        color: DarvaColors.purple,
                      ),
                    ),
                  ),
                  if (product.badge != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: DarvaColors.gold,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          product.badge!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: DarvaColors.purpleDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.desc,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: DarvaColors.muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.priceLabel,
                    style: const TextStyle(
                      color: DarvaColors.purple,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}


Widget darvaTitle(String text) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    Image.asset('assets/cakes/logo_darva.png', height: 26),
    const SizedBox(width: 10),
    Container(width: 1, height: 22, color: DarvaColors.mauve),
    const SizedBox(width: 10),
    Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
  ],
);

Widget sectionTitle(String title) => Padding(
  padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
  child: Text(
    title,
    style: const TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.bold,
      color: DarvaColors.purpleDark,
    ),
  ),
);

// ---------------------------------------------------------------------------
// Home
// ---------------------------------------------------------------------------
class HomePage extends StatelessWidget {
  final void Function(Product) onProduct;
  final VoidCallback onSeeMenu;
  final VoidCallback onCustomCake;

  const HomePage({
    super.key,
    required this.onProduct,
    required this.onSeeMenu,
    required this.onCustomCake,
  });

  @override
  Widget build(BuildContext context) {
    final best = products.where((p) => p.badge != null).toList();
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/cakes/logo_darva.png', height: 34),
      ),
      body: ListView(
        children: [
          // Hero — coming soon, no opening date yet.
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color: DarvaColors.purple,
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: _BoxStripes()),
                Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'شي حلو يتغلّف..',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'قريباً في حي الازدهار، الرياض\nكل مناسبة تستاهل كيكة من دارفا',
                  style: TextStyle(color: Colors.white70, height: 1.6),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: onSeeMenu,
                  style: FilledButton.styleFrom(
                    backgroundColor: DarvaColors.gold,
                  ),
                  child: const Text('تصفح المنيو'),
                ),
                ],
                ),
              ],
            ),
          ),
          // اصنع كيكتك بنفسك
          Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: DarvaColors.cream,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: DarvaColors.gold, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.auto_awesome,
                  size: 44,
                  color: DarvaColors.purple,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'اصنع كيكتك بنفسك 🎂',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: DarvaColors.purpleDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'اختر النكهة والحشوة واللون والإضافات، وشوف شكلها قبل ما تطلب.',
                        style: TextStyle(color: DarvaColors.muted, height: 1.5),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: onCustomCake,
                        child: const Text('ابدأ التصميم'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          sectionTitle('الأكثر تميزاً'),
          SizedBox(
            height: 270,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: best.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => SizedBox(
                width: 200,
                child: ProductCard(
                  product: best[i],
                  onTap: () => onProduct(best[i]),
                ),
              ),
            ),
          ),
          sectionTitle('كل الكيك'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: products.length,
            itemBuilder: (_, i) => ProductCard(
              product: products[i],
              onTap: () => onProduct(products[i]),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Menu with search + categories
// ---------------------------------------------------------------------------
class MenuPage extends StatefulWidget {
  final void Function(Product) onProduct;
  const MenuPage({super.key, required this.onProduct});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _category = 'all';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final visible = products.where((p) {
      final inCategory = _category == 'all' || p.category == _category;
      final inQuery = _query.isEmpty || p.name.contains(_query);
      return inCategory && inQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: darvaTitle('المنيو')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim()),
              decoration: InputDecoration(
                hintText: 'ابحث عن كيكة..',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: DarvaColors.cream,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              children: [
                for (final entry in categories.entries)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(entry.value),
                      selected: _category == entry.key,
                      selectedColor: DarvaColors.purple,
                      labelStyle: TextStyle(
                        color: _category == entry.key
                            ? Colors.white
                            : DarvaColors.purpleDark,
                      ),
                      onSelected: (_) =>
                          setState(() => _category = entry.key),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? const Center(child: Text('ما لقينا شي بهالاسم'))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                    itemCount: visible.length,
                    itemBuilder: (_, i) => ProductCard(
                      product: visible[i],
                      onTap: () => widget.onProduct(visible[i]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Product detail: size, cake message, quantity
// ---------------------------------------------------------------------------
class ProductPage extends StatefulWidget {
  final Product product;
  final void Function(CartItem) onAddToCart;

  const ProductPage({
    super.key,
    required this.product,
    required this.onAddToCart,
  });

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  String _size = 'وسط';
  int _qty = 1;
  final _messageController = TextEditingController();
  Color? _customColor;
  double _customHue = 280;
  double _customSat = 0.65;
  double _customVal = 0.85;
  final _hexController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    return Scaffold(
      appBar: AppBar(title: darvaTitle(product.name)),
      body: ListView(
        children: [
          Image.network(
            product.img,
            height: 300,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 300,
              color: DarvaColors.lilac,
              child: const Icon(
                Icons.cake,
                size: 72,
                color: DarvaColors.purple,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: DarvaColors.purpleDark,
                        ),
                      ),
                    ),
                    Text(
                      product.priceLabel,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: DarvaColors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  product.desc,
                  style: const TextStyle(
                    color: DarvaColors.muted,
                    height: 1.6,
                  ),
                ),
                sectionTitle('المقاس'),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final entry in sizes.entries)
                      ChoiceChip(
                        label: Text('${entry.key} · ${entry.value}'),
                        selected: _size == entry.key,
                        selectedColor: DarvaColors.purple,
                        labelStyle: TextStyle(
                          color: _size == entry.key
                              ? Colors.white
                              : DarvaColors.purpleDark,
                        ),
                        onSelected: (_) => setState(() => _size = entry.key),
                      ),
                  ],
                ),
                sectionTitle('رسالة على الكيكة (اختياري)'),
                TextField(
                  controller: _messageController,
                  maxLength: 40,
                  decoration: InputDecoration(
                    hintText: 'مثال: كل عام وانت بخير',
                    filled: true,
                    fillColor: DarvaColors.cream,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الكمية',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: DarvaColors.purpleDark,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: _qty > 1
                              ? () => setState(() => _qty--)
                              : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            '$_qty',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => setState(() => _qty++),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    widget.onAddToCart(
                      CartItem(
                        product: product,
                        size: _size,
                        message: _messageController.text.trim(),
                        qty: _qty,
                      ),
                    );
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('أضفنا ${product.name} إلى السلة'),
                        backgroundColor: DarvaColors.purple,
                      ),
                    );
                  },
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('أضف إلى السلة'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Cart + demo checkout
// ---------------------------------------------------------------------------
class CartPage extends StatefulWidget {
  final List<CartItem> cart;
  final void Function(CartItem, int) onChangeQty;
  final VoidCallback onClearCart;

  const CartPage({
    super.key,
    required this.cart,
    required this.onChangeQty,
    required this.onClearCart,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool _delivery = false; // false = pickup from branch

  @override
  Widget build(BuildContext context) {
    if (widget.cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: darvaTitle('السلة')),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 72,
                color: DarvaColors.mauve,
              ),
              SizedBox(height: 12),
              Text('سلتك فارغة — اختر كيكتك المفضلة وابدأ.'),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: darvaTitle('السلة')),
      body: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: widget.cart.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, i) {
                final item = widget.cart[i];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      item.product.img,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 56,
                        height: 56,
                        color: DarvaColors.lilac,
                        child: const Icon(Icons.cake, color: DarvaColors.purple),
                      ),
                    ),
                  ),
                  title: Text(item.product.name),
                  subtitle: Text(
                    'مقاس ${item.size}'
                    '${item.message.isEmpty ? '' : ' · «${item.message}»'}'
                    '\n${item.product.priceLabel}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () => widget.onChangeQty(item, -1),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${item.qty}'),
                      IconButton(
                        onPressed: () => widget.onChangeQty(item, 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            decoration: const BoxDecoration(
              color: DarvaColors.cream,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      icon: Icon(Icons.storefront_outlined),
                      label: Text('استلام من الفرع'),
                    ),
                    ButtonSegment(
                      value: true,
                      icon: Icon(Icons.delivery_dining_outlined),
                      label: Text('توصيل'),
                    ),
                  ],
                  selected: {_delivery},
                  onSelectionChanged: (s) =>
                      setState(() => _delivery = s.first),
                ),
                const SizedBox(height: 12),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المجموع',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '000 ر.س',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: DarvaColors.purple,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'الأسعار مؤقتة (000) — الدفع الحقيقي يشتغل بعد تحديد الأسعار.',
                  style: TextStyle(color: DarvaColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    widget.onClearCart();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OrderStatusPage(delivery: _delivery),
                      ),
                    );
                  },
                  child: const Text('تأكيد الطلب (تجريبي)'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Order status (demo)
// ---------------------------------------------------------------------------
class OrderStatusPage extends StatelessWidget {
  final bool delivery;
  const OrderStatusPage({super.key, required this.delivery});

  @override
  Widget build(BuildContext context) {
    final steps = [
      ('استلمنا طلبك', true),
      ('قيد التحضير', true),
      (delivery ? 'طلع للتوصيل' : 'جاهز للاستلام', false),
      (delivery ? 'وصل' : 'تم الاستلام', false),
    ];
    return Scaffold(
      appBar: AppBar(title: darvaTitle('حالة الطلب')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Icon(
              Icons.check_circle,
              size: 80,
              color: DarvaColors.purple,
            ),
            const SizedBox(height: 12),
            const Text(
              'شكراً! طلبك التجريبي تأكد',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: DarvaColors.purpleDark,
              ),
            ),
            const SizedBox(height: 32),
            for (final (label, done) in steps)
              ListTile(
                leading: Icon(
                  done ? Icons.check_circle : Icons.radio_button_unchecked,
                  color: done ? DarvaColors.purple : DarvaColors.muted,
                ),
                title: Text(
                  label,
                  style: TextStyle(
                    color: done ? DarvaColors.text : DarvaColors.muted,
                    fontWeight: done ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('رجوع'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Loyalty — لحظات دارفا (proposal: 1 SAR = 1 point, 100 points = 5 SAR)
// ---------------------------------------------------------------------------
class LoyaltyPage extends StatelessWidget {
  const LoyaltyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tiers = [
      ('لحظة', 'من التسجيل', 'نقطة مقابل كل ريال'),
      ('موف', 'بعد 500 ر.س سنوياً', '1.25× نقاط'),
      ('ذهبي', 'بعد 1,500 ر.س سنوياً', '1.5× نقاط + توصيل مجاني شهرياً'),
    ];
    return Scaffold(
      appBar: AppBar(title: darvaTitle('لحظات دارفا')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [DarvaColors.purple, DarvaColors.mauve],
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نقاطي',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Text(
                  '100 نقطة',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'هدية التسجيل · كل 100 نقطة = 5 ر.س خصم',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          sectionTitle('المستويات'),
          for (final (name, condition, perk) in tiers)
            Card(
              elevation: 0,
              color: DarvaColors.cream,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                leading: const Icon(Icons.star, color: DarvaColors.gold),
                title: Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('$condition · $perk'),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'التسجيل يفتح مع الافتتاح قريباً في حي الازدهار، الرياض.',
            style: TextStyle(color: DarvaColors.muted),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Account
// ---------------------------------------------------------------------------
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.receipt_long_outlined, 'طلباتي'),
      (Icons.location_on_outlined, 'عناويني'),
      (Icons.notifications_outlined, 'الإشعارات'),
      (Icons.favorite_outline, 'المفضلة'),
      (Icons.help_outline, 'المساعدة'),
    ];
    return Scaffold(
      appBar: AppBar(title: darvaTitle('حسابي')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const CircleAvatar(
            radius: 40,
            backgroundColor: DarvaColors.lilac,
            child: Icon(Icons.person, size: 40, color: DarvaColors.purple),
          ),
          const SizedBox(height: 12),
          const Text(
            'أهلاً بك في دارفا',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: DarvaColors.purpleDark,
            ),
          ),
          const Text(
            'صنعت لأجمل اللحظات · حي الازدهار، الرياض',
            textAlign: TextAlign.center,
            style: TextStyle(color: DarvaColors.muted),
          ),
          const SizedBox(height: 24),
          for (final (icon, label) in items)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: Color(0xFFE8DFF0)),
              ),
              child: ListTile(
                leading: Icon(icon, color: DarvaColors.purple),
                title: Text(label),
                trailing: const Icon(Icons.chevron_left),
                onTap: () {},
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// اصنع كيكتك بنفسك — custom cake builder with live preview
// ---------------------------------------------------------------------------
class CustomCakePage extends StatefulWidget {
  final void Function(CartItem) onAddToCart;
  const CustomCakePage({super.key, required this.onAddToCart});

  @override
  State<CustomCakePage> createState() => _CustomCakePageState();
}

class _CustomCakePageState extends State<CustomCakePage> {
  String _flavor = 'شوكولاتة';
  String _filling = 'غاناش شوكولاتة';
  String _shape = 'دائرية';
  String _size = 'وسط';
  int _layers = 2;
  int _qty = 1;
  Color _frosting = const Color(0xFFF6E7F2);
  String _frostingName = 'وردي فاتح';
  final Set<String> _toppings = {};
  final Set<String> _addons = {};
  int _step = 0;
  String _shapeName = 'كلاسيك دائرية';
  String _topCategory = 'الكل';
  final _messageController = TextEditingController();
  Color? _customColor;
  double _customHue = 280;
  double _customSat = 0.65;
  double _customVal = 0.85;
  final _hexController = TextEditingController();

  static const _flavors = ['شوكولاتة', 'فانيليا', 'فراولة', 'فستق', 'ليمون', 'تمر', 'عسل', 'ريد فيلفت'];
  static const _fillings = ['غاناش شوكولاتة', 'كريمة فانيليا', 'فراولة طازجة', 'كراميل مملح', 'فستق', 'لوتس', 'بدون حشوة'];
  static const _shapes = ['دائرية', 'دبل بارل', 'مربعة', 'قلب'];
  static const _toppingOptions = ['فراولة', 'توت', 'شوكولاتة', 'مكسرات', 'ورد', 'شموع', 'ذهب صالح للأكل', 'فواكه مشكلة'];
  static const _frostings = <String, Color>{
    'أبيض': Color(0xFFFFFFFF),
    'وردي فاتح': Color(0xFFF6E7F2),
    'موف': Color(0xFFB794C9),
    'بنفسجي': Color(0xFF5B2A86),
    'ذهبي': Color(0xFFC6A16B),
    'شوكولاتة': Color(0xFF5C3A21),
    'أخضر فستقي': Color(0xFFB7C9A8),
    'أزرق سماوي': Color(0xFFB9D9EB),
  };

  @override
  void dispose() {
    _messageController.dispose();
    _hexController.dispose();
    super.dispose();
  }

  String get _summary =>
      '$_flavor · حشوة $_filling · $_shape · $_layers طبقات · تغليف $_frostingName'
      '${_toppings.isEmpty ? '' : ' · ${_toppings.join('، ')}'}'
      '${_addons.isEmpty ? '' : ' · إضافات: ${_addons.join('، ')}'}';

  Widget _chips(List<String> options, String selected, ValueChanged<String> onPick) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in options)
          ChoiceChip(
            label: Text(option),
            selected: selected == option,
            selectedColor: DarvaColors.purple,
            labelStyle: TextStyle(
              color: selected == option ? Colors.white : DarvaColors.purpleDark,
            ),
            onSelected: (_) => setState(() => onPick(option)),
          ),
      ],
    );
  }

  static const _toppingCake = {
    'فراولة': 'strawberry',
    'توت': 'berries',
    'شوكولاتة': 'chocolate',
    'مكسرات': 'nuts',
    'ورد': 'roses',
    'فواكه مشكلة': 'fruits',
    'ذهب صالح للأكل': 'gold',
    'شموع': 'candles',
  };

  String get _frostingKey => switch (_frostingName) {
        'أبيض' => 'white',
        'وردي فاتح' => 'pink',
        'موف' => 'mauve',
        'بنفسجي' => 'purple',
        'ذهبي' => 'gold',
        'شوكولاتة' => 'chocolate',
        'أخضر فستقي' => 'pistachio',
        _ => 'blue',
      };

  String get _customHex {
    final c = _customColor ?? _frosting;
    final v = c.toARGB32() & 0xFFFFFF;
    return '#${v.toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  void _applyCustom({bool fromHex = false}) {
    _customColor =
        HSVColor.fromAHSV(1, _customHue, _customSat, _customVal).toColor();
    _frosting = _customColor!;
    _frostingName = 'لون مخصص $_customHex';
    if (!fromHex) _hexController.text = _customHex;
  }

  String get _plainShape => _shape == 'مربعة'
      ? 'square'
      : _shape == 'قلب'
          ? (_size == 'صغير' ? 'heart_small' : 'heart_large')
          : _shape == 'دبل بارل'
              ? 'barrel'
              : _layers == 3
                  ? 'tier3'
                  : _layers == 1
                      ? (_size == 'صغير' ? 'mini' : 'layer1')
                      : 'round';

  // Recolored variants keep fruit/topping colors natural: only the light
  // pink frosting pixels were recolored offline, never the toppings.
  String _colored(String asset) {
    if (_frostingKey == 'pink') return asset;
    return asset.replaceFirst('.jpg', '__$_frostingKey.jpg');
  }

  String get _plainWhiteAsset {
    if (_shape == 'مربعة') return 'assets/cakes/white_square.jpg';
    if (_shape == 'قلب') {
      return _size == 'صغير'
          ? 'assets/cakes/white_heart_small.jpg'
          : 'assets/cakes/white_heart_large.jpg';
    }
    if (_shape == 'دبل بارل') return 'assets/cakes/white_barrel.jpg';
    if (_layers == 1 && _size == 'صغير') return 'assets/cakes/white_mini.jpg';
    if (_layers == 1) return 'assets/cakes/white_layer1.jpg';
    if (_layers == 3) return 'assets/cakes/white_tier3.jpg';
    return 'assets/cakes/white_round.jpg';
  }

  String get _cakeAsset {
    // Shape step: plain white cake, no topping, so the shape reads clearly.
    if (_step == 0) return _plainWhiteAsset;
    final first = _toppings.isEmpty
        ? null
        : _toppingOptions.firstWhere(_toppings.contains);
    if (first != null) {
      final t = _toppingCake[first];
      if (_shape == 'مربعة') return _colored('assets/cakes/square_$t.jpg');
      if (_shape == 'قلب') {
        return _colored(_size == 'صغير'
            ? 'assets/cakes/heart_${t}_small.jpg'
            : 'assets/cakes/heart_${t}_large.jpg');
      }
      if (_shape == 'دبل بارل') return _colored('assets/cakes/barrel_$t.jpg');
      if (_layers == 1 &&
          ['strawberry', 'berries', 'chocolate', 'roses'].contains(t)) {
        return _colored('assets/cakes/layer1_$t.jpg');
      }
      if (_layers == 3 &&
          ['strawberry', 'berries', 'chocolate', 'roses'].contains(t)) {
        return _colored('assets/cakes/tier3_$t.jpg');
      }
      return _colored('assets/cakes/with_${t}_pink.jpg');
    }
    return 'assets/cakes/plain_${_plainShape}__$_frostingKey.jpg';
  }

  static const _toppingAssets = {
    'فراولة': 'assets/cakes/top_strawberry.png',
    'توت': 'assets/cakes/top_berries.png',
    'شوكولاتة': 'assets/cakes/top_chocolate.png',
    'مكسرات': 'assets/cakes/top_nuts.png',
    'ورد': 'assets/cakes/top_roses.png',
    'فواكه مشكلة': 'assets/cakes/top_fruits.png',
    'ذهب صالح للأكل': 'assets/cakes/top_gold.png',
    'شموع': 'assets/cakes/top_candles.png',
  };

  Widget _preview() {
    const flavorAssets = {
      'شوكولاتة': 'assets/cakes/flavor_chocolate.jpg',
      'فانيليا': 'assets/cakes/flavor_vanilla.jpg',
      'فراولة': 'assets/cakes/flavor_strawberry.jpg',
      'فستق': 'assets/cakes/flavor_pistachio.jpg',
      'ليمون': 'assets/cakes/flavor_lemon.jpg',
      'تمر': 'assets/cakes/flavor_date.jpg',
      'عسل': 'assets/cakes/flavor_honey.jpg',
      'ريد فيلفت': 'assets/cakes/flavor_redvelvet.jpg',
    };
    final flavorShape = _shape == 'مربعة'
        ? 'square_'
        : _shape == 'قلب'
            ? 'heart_'
            : _shape == 'دبل بارل'
                ? 'barrel_'
                : _layers == 3
                    ? 'tier3_'
                    : '';
    final asset = _step == 1
        ? flavorAssets[_flavor]!
            .replaceFirst('flavor_', 'flavor_$flavorShape')
        : _cakeAsset;
    final useCustom = _customColor != null && _step >= 2;
    Widget cake = useCustom
        ? ColorFiltered(
            colorFilter: ColorFilter.mode(_customColor!, BlendMode.modulate),
            child: Image.asset('assets/cakes/cutout_$_plainShape.png',
                fit: BoxFit.contain),
          )
        : Image.asset(asset, fit: BoxFit.contain);
    final chosen = useCustom
        ? _toppingOptions.where(_toppings.contains).toList()
        : const <String>[];
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8DFF0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: Padding(padding: const EdgeInsets.all(8), child: cake)),
          // Topping layer extracted from the real topped-cake photo, so it
          // sits naturally on top and keeps its own colors.
          for (final topping in chosen)
            Positioned(
              top: 30,
              left: 0,
              right: 0,
              child: Center(
                child: FractionallySizedBox(
                  widthFactor: const {
                    'round': 0.52,
                    'square': 0.50,
                    'heart_small': 0.42,
                    'heart_large': 0.55,
                    'barrel': 0.42,
                    'tier3': 0.34,
                    'layer1': 0.52,
                    'mini': 0.40,
                  }[_plainShape] ??
                      0.50,
                  child: Image.asset(
                    'assets/cakes/toplayer_${_plainShape}_${_toppingCake[topping]}.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          if (false)
            Positioned(
              top: _layers == 3 ? -6 : 8,
              child: Image.asset(
                _toppingAssets['شموع']!,
                width: 110,
                height: 150,
                fit: BoxFit.contain,
              ),
            ),
          if (_messageController.text.trim().isNotEmpty)
            Positioned(
              bottom: 92,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _messageController.text.trim(),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: DarvaColors.purpleDark,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }


  // ---- Lola-style layout: header / fixed preview / left step rail / pane / Next ----
  static const _steps = [
    (Icons.cake_outlined, 'الشكل'),
    (Icons.icecream_outlined, 'النكهة'),
    (Icons.palette_outlined, 'اللون'),
    (Icons.auto_awesome_outlined, 'التزيين'),
    (Icons.text_fields, 'الكتابة والطباعة'),
  ];

  // name, shape, size, layers, servings, dims, asset, popular
  static const _shapeCards = [
    ('ميني كيك', 'دائرية', 'صغير', 1, 'يكفي ٢–٤ أشخاص', '٠٫٦ كجم | ٤×٤', 'assets/cakes/white_mini.jpg', false),
    ('كلاسيك دائرية', 'دائرية', 'وسط', 2, 'يكفي ٨–١٠ أشخاص', '١٫٦ كجم | ٦×٦×٦', 'assets/cakes/white_round.jpg', true),
    ('قلب صغير', 'قلب', 'صغير', 2, 'يكفي ٤–٦ أشخاص', '٠٫٩ كجم | ٥×٥', 'assets/cakes/white_heart_small.jpg', false),
    ('قلب كبير', 'قلب', 'كبير', 2, 'يكفي ١٢–١٦ شخص', '٢٫٢ كجم | ٨×٨', 'assets/cakes/white_heart_large.jpg', false),
    ('كلاسيك مربعة', 'مربعة', 'وسط', 1, 'يكفي ١٠–١٢ شخص', '١٫٨ كجم | ٦×٦×٦', 'assets/cakes/white_square.jpg', true),
    ('دبل بارل', 'دبل بارل', 'كبير', 2, 'يكفي ١٢–١٨ شخص', '٢٫٤ كجم | ٦×٦×٩', 'assets/cakes/white_barrel.jpg', false),
    ('ثلاث طبقات', 'دائرية', 'كبير', 3, 'يكفي ١٦–٢٤ شخص', '٣ كجم | ٨×٦×٤', 'assets/cakes/white_tier3.jpg', false),
    ('طبقة واحدة', 'دائرية', 'وسط', 1, 'يكفي ٦–٨ أشخاص', '١ كجم | ٧×٧', 'assets/cakes/white_layer1.jpg', false),
  ];

  Widget _shapePane() {
    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(12),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 0.72,
      children: [
        for (final c in _shapeCards)
          InkWell(
            onTap: () => setState(() {
              _shapeName = c.$1;
              _shape = c.$2;
              _size = c.$3;
              _layers = c.$4;
            }),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _shapeName == c.$1
                    ? const Color(0xFFFDF0F6)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Image.asset(c.$7, fit: BoxFit.contain)),
                  Text(c.$1,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(c.$5,
                      style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  Text(c.$6,
                      style: const TextStyle(color: Colors.grey, fontSize: 11)),
                  if (c.$8)
                    Container(
                      margin: const EdgeInsets.only(top: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF0F6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text('★ الأكثر طلباً',
                          style: TextStyle(
                              fontSize: 10, color: DarvaColors.purple)),
                    ),
                  const Text('000 ر.س',
                      style: TextStyle(
                          color: DarvaColors.purple,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _flavorPane() {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        const Text('نكهة الكيكة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.15,
          children: [
            for (final entry in const {
              'شوكولاتة': 'assets/cakes/flavor_chocolate.jpg',
              'فانيليا': 'assets/cakes/flavor_vanilla.jpg',
              'فراولة': 'assets/cakes/flavor_strawberry.jpg',
              'فستق': 'assets/cakes/flavor_pistachio.jpg',
              'ليمون': 'assets/cakes/flavor_lemon.jpg',
              'تمر': 'assets/cakes/flavor_date.jpg',
              'عسل': 'assets/cakes/flavor_honey.jpg',
              'ريد فيلفت': 'assets/cakes/flavor_redvelvet.jpg',
            }.entries)
              InkWell(
                onTap: () => setState(() => _flavor = entry.key),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: _flavor == entry.key
                        ? const Color(0xFFFDF0F6)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Expanded(
                          child: Image.asset(
                            entry.value.replaceFirst(
                                'flavor_',
                                'flavor_${_shape == 'مربعة' ? 'square_' : _shape == 'قلب' ? 'heart_' : _shape == 'دبل بارل' ? 'barrel_' : _layers == 3 ? 'tier3_' : ''}'),
                            fit: BoxFit.contain)),
                      Text(entry.key,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        const Text('الحشوة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        _chips(_fillings, _filling, (v) => _filling = v),
      ],
    );
  }

  Widget _colorPane() {
    final colors = _frostings.entries.toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('اختار لونك من البالتة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        // Full color palette: drag to pick any hue/saturation.
        LayoutBuilder(builder: (context, constraints) {
          final size = math.min(constraints.maxWidth, 260.0);
          void pick(Offset pos) {
            final dx = pos.dx - size / 2;
            final dy = pos.dy - size / 2;
            final dist = math.sqrt(dx * dx + dy * dy);
            if (dist > size / 2) return;
            setState(() {
              _customHue = (math.atan2(dy, dx) * 180 / math.pi + 360) % 360;
              _customSat = (dist / (size / 2)).clamp(0.0, 1.0);
              _applyCustom();
            });
          }

          return Center(
            child: GestureDetector(
              onTapDown: (d) => pick(d.localPosition),
              onPanUpdate: (d) => pick(d.localPosition),
              child: CustomPaint(
                size: Size(size, size),
                painter: _PalettePainter(_customHue, _customSat, _customVal),
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        Row(children: [
          const Text('الإضاءة'),
          Expanded(
            child: Slider(
              value: _customVal,
              min: 0.15,
              max: 1,
              activeColor: DarvaColors.purple,
              onChanged: (v) => setState(() {
                _customVal = v;
                _applyCustom();
              }),
            ),
          ),
        ]),
        Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _customColor ?? _frosting,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE8DFF0)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _hexController,
              textDirection: TextDirection.ltr,
              decoration: const InputDecoration(
                labelText: 'كود اللون HEX',
                hintText: '#5B2A86',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onSubmitted: (text) {
                final hex = text.trim().replaceAll('#', '');
                final value = int.tryParse(hex, radix: 16);
                if (hex.length == 6 && value != null) {
                  setState(() {
                    final hsv = HSVColor.fromColor(Color(0xFF000000 | value));
                    _customHue = hsv.hue;
                    _customSat = hsv.saturation;
                    _customVal = hsv.value.clamp(0.15, 1.0);
                    _applyCustom(fromHex: true);
                  });
                }
              },
            ),
          ),
        ]),
        const SizedBox(height: 16),
        const Text('أو اختار لون جاهز',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            for (final entry in colors)
              InkWell(
                onTap: () => setState(() {
                  _customColor = null;
                  _frosting = entry.value;
                  _frostingName = entry.key;
                  _hexController.text =
                      '#${(entry.value.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
                }),
                child: Container(
                  decoration: BoxDecoration(
                    color: entry.value,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: _customColor == null && _frostingName == entry.key
                          ? DarvaColors.purple
                          : const Color(0xFFE8DFF0),
                      width:
                          _customColor == null && _frostingName == entry.key
                              ? 3
                              : 1,
                    ),
                  ),
                  child: _customColor == null && _frostingName == entry.key
                      ? Icon(Icons.check,
                          color: entry.value.computeLuminance() > 0.5
                              ? DarvaColors.purple
                              : Colors.white)
                      : null,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _toppingsPane() {
    const categories = ['الكل', 'عيد ميلاد', 'حب', 'ريترو', 'احتفال', 'ذهب'];
    return Column(
      children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final cat in categories)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: _topCategory == cat,
                    selectedColor: DarvaColors.purple,
                    labelStyle: TextStyle(
                        color: _topCategory == cat
                            ? Colors.white
                            : DarvaColors.purpleDark),
                    onSelected: (_) => setState(() => _topCategory = cat),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: GridView.count(
            crossAxisCount: 3,
            padding: const EdgeInsets.all(12),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 0.8,
            children: [
              for (final topping in _toppingOptions.where((t) =>
                  _topCategory == 'الكل' ||
                  const {
                    'عيد ميلاد': ['شموع', 'فواكه مشكلة'],
                    'حب': ['ورد', 'فراولة'],
                    'ريترو': ['توت', 'مكسرات'],
                    'احتفال': ['شوكولاتة', 'شموع'],
                    'ذهب': ['ذهب صالح للأكل'],
                  }[_topCategory]!
                      .contains(t)))
                InkWell(
                  onTap: () => setState(() {
                    if (_toppings.contains(topping)) {
                      _toppings.remove(topping);
                    } else {
                      _toppings
                        ..clear()
                        ..add(topping);
                    }
                  }),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _toppings.contains(topping)
                          ? const Color(0xFFFDF0F6)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(_toppingAssets[topping]!,
                              fit: BoxFit.contain),
                        ),
                        Text(topping,
                            style: const TextStyle(fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _writePane() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('الكتابة على الكيكة',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        TextField(
          controller: _messageController,
          maxLength: 40,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'مثال: كل عام وانت بخير',
            filled: true,
            fillColor: DarvaColors.cream,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('إضافات مع الطلب',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final addon in [
              'شموع إضافية',
              'توبر احتفال',
              'بالون',
              'كارت إهداء',
              'صورة مطبوعة على الكيكة'
            ])
              FilterChip(
                label: Text(addon),
                selected: _addons.contains(addon),
                selectedColor: DarvaColors.lilac,
                checkmarkColor: DarvaColors.purple,
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _addons.add(addon);
                  } else {
                    _addons.remove(addon);
                  }
                }),
              ),
          ],
        ),
        if (_addons.contains('صورة مطبوعة على الكيكة'))
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('رفع الصورة هيتفعّل مع إطلاق الطلب الحقيقي.',
                style: TextStyle(color: DarvaColors.muted, fontSize: 12)),
          ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('الكمية',
                style:
                    TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed:
                      _qty > 1 ? () => setState(() => _qty--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text('$_qty',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                ),
                IconButton.filledTonal(
                  onPressed: () => setState(() => _qty++),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(_summary,
            style: const TextStyle(color: DarvaColors.muted, height: 1.6)),
      ],
    );
  }

  void _addToCart() {
    widget.onAddToCart(
      CartItem(
        product: Product(
          id: 999,
          name: 'كيكة مصممة بنفسك',
          desc: '$_shapeName · $_summary',
          price: 0,
          category: 'custom',
          img: products[2].img,
        ),
        size: _size,
        message: _messageController.text.trim(),
        qty: _qty,
      ),
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('أضفنا كيكتك المصممة إلى السلة 🎂'),
        backgroundColor: DarvaColors.purple,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final panes = [_shapePane, _flavorPane, _colorPane, _toppingsPane, _writePane];
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header: back + title | live price + share
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios,
                        color: DarvaColors.purple),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Text('صمّم كيكتك',
                      style: TextStyle(
                          fontSize: 21, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Image.asset('assets/cakes/logo_darva.png', height: 26),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('000 ر.س',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: DarvaColors.purple)),
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: DarvaColors.purple),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(5),
                          child: Icon(Icons.ios_share,
                              size: 15, color: DarvaColors.purple),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            // Fixed preview
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _preview(),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 24, top: 2),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      width: 7,
                      height: 7,
                      margin: const EdgeInsets.only(right: 5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0
                            ? DarvaColors.purple
                            : const Color(0xFFE8DFF0),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            // Rail (left) + options pane + Next
            Expanded(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 64,
                      color: DarvaColors.purpleDark,
                      child: Column(
                        children: [
                          for (var i = 0; i < _steps.length; i++)
                            Expanded(
                              child: InkWell(
                                onTap: () => setState(() => _step = i),
                                child: Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: _step == i
                                        ? DarvaColors.purple
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(_steps[i].$1,
                                              color: Colors.white, size: 24),
                                          const SizedBox(height: 4),
                                          Text(_steps[i].$2,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10)),
                                        ],
                                      ),
                                      if (i < _step)
                                        const Positioned(
                                          top: 2,
                                          right: 2,
                                          child: CircleAvatar(
                                            radius: 8,
                                            backgroundColor:
                                                Color(0xFF7AC74F),
                                            child: Icon(Icons.check,
                                                size: 11, color: Colors.white),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Column(
                          children: [
                            Expanded(child: panes[_step]()),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                              child: SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: DarvaColors.purple,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _step < 4
                                      ? () => setState(() => _step++)
                                      : _addToCart,
                                  child: Text(
                                      _step < 4 ? 'التالي' : 'أضف إلى السلة',
                                      style: const TextStyle(fontSize: 16)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PalettePainter extends CustomPainter {
  final double hue;
  final double sat;
  final double val;
  const _PalettePainter(this.hue, this.sat, this.val);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const steps = 72;
    for (var ring = 0; ring < 10; ring++) {
      final r0 = radius * ring / 10;
      final r1 = radius * (ring + 1) / 10;
      for (var i = 0; i < steps; i++) {
        final a0 = i * 2 * math.pi / steps;
        final a1 = (i + 1) * 2 * math.pi / steps;
        final color = HSVColor.fromAHSV(
                1, i * 360 / steps, (ring + 0.5) / 10, val)
            .toColor();
        final path = Path()
          ..moveTo(center.dx + r0 * math.cos(a0), center.dy + r0 * math.sin(a0))
          ..lineTo(center.dx + r1 * math.cos(a0), center.dy + r1 * math.sin(a0))
          ..arcTo(Rect.fromCircle(center: center, radius: r1), a0, a1 - a0,
              false)
          ..lineTo(center.dx + r0 * math.cos(a1), center.dy + r0 * math.sin(a1))
          ..arcTo(Rect.fromCircle(center: center, radius: r0), a1, a0 - a1,
              false)
          ..close();
        canvas.drawPath(path, Paint()..color = color);
      }
    }
    final angle = hue * math.pi / 180;
    final marker = Offset(center.dx + radius * sat * math.cos(angle),
        center.dy + radius * sat * math.sin(angle));
    canvas.drawCircle(marker, 11, Paint()..color = Colors.white);
    canvas.drawCircle(
        marker,
        8,
        Paint()
          ..color = HSVColor.fromAHSV(1, hue, sat, val).toColor());
  }

  @override
  bool shouldRepaint(_PalettePainter old) =>
      old.hue != hue || old.sat != sat || old.val != val;
}

// Vertical mauve/off-white stripes from Darva packaging boxes.
class _BoxStripes extends StatelessWidget {
  const _BoxStripes();
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: CustomPaint(painter: _StripesPainter(), size: Size.infinite),
    );
  }
}

class _StripesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = DarvaColors.cream.withValues(alpha: 0.16);
    const stripe = 14.0;
    for (double x = 0; x < size.width; x += stripe * 2) {
      canvas.drawRect(Rect.fromLTWH(x, 0, stripe, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
