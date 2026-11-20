import 'package:material_ui/material_ui.dart';

class EcommerceHomeScreen extends StatefulWidget {
  const EcommerceHomeScreen({super.key});

  @override
  State<EcommerceHomeScreen> createState() => _EcommerceHomeScreenState();
}

class _EcommerceHomeScreenState extends State<EcommerceHomeScreen> {
  static const _ink = Color(0xFF20231F);
  static const _muted = Color(0xFF777B74);
  static const _accent = Color(0xFF55745B);
  static const _background = Color(0xFFF7F7F2);
  static const _restaurantName = 'BALANCIKA DEMO';
  static const _tagline = 'Khmer Kitchen & Coffee';

  final _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final Map<String, int> _cart = {};

  static const _categories = [
    'All',
    'Rice & Bowls',
    'Grilled',
    'Noodles',
    'Soups',
    'Veggies',
    'Drinks',
    'Sweets',
  ];

  static const _items = [
    _MenuItem(
      name: 'Amok Trey',
      imageUrl: 'assets/images/fish-amok.jpg',
      category: 'Soups',
      description:
          'Steamed fish curry in coconut milk with kroeung, gently cooked in banana leaves and crowned with silky coconut cream.',
      price: 8.75,
      tag: 'NATIONAL DISH',
    ),
    _MenuItem(
      name: 'Beef Lok Lak',
      imageUrl: 'assets/images/beef-lok-lak.jpg',
      category: 'Grilled',
      description:
          'Wok-seared beef cubes marinated in oyster sauce and Kampot pepper, served with fresh lettuce, tomato and lime dipping sauce.',
      price: 10.00,
      tag: 'BESTSELLER',
    ),
    _MenuItem(
      name: 'Bai Sach Chrouk',
      imageUrl: 'assets/images/bai-sach-chrouk.jpg',
      category: 'Rice & Bowls',
      description:
          'Thinly sliced pork marinated in garlic and coconut milk, grilled over charcoal and served over broken rice.',
      price: 6.25,
      tag: 'BREAKFAST CLASSIC',
    ),
    _MenuItem(
      name: 'Kuy Teav',
      imageUrl: 'assets/images/kuy-teav.jpg',
      category: 'Noodles',
      description:
          'Clear rice-noodle soup with slow-simmered pork bone broth, sliced pork, shrimp and beef balls.',
      price: 5.00,
      tag: 'FAN FAVORITE',
    ),
    _MenuItem(
      name: 'Num Banh Chok',
      imageUrl: 'assets/images/num-banh-chok.jpg',
      category: 'Noodles',
      description:
          'Fresh rice noodles topped with a fragrant fish curry gravy, crisp banana blossom, cucumber and fresh herbs.',
      price: 5.50,
      tag: "GRANDMA'S RECIPE",
    ),
    _MenuItem(
      name: 'Sach Moan Cha Kroeung',
      imageUrl: 'assets/images/sach-moan-cha-kroeung.jpg',
      category: 'Grilled',
      description:
          'Sliced chicken stir-fried with lemongrass–kroeung paste, bell peppers and fresh basil.',
      price: 7.50,
    ),
    _MenuItem(
      name: 'Somlar Kako',
      imageUrl: 'assets/images/somlar-kako.jpg',
      category: 'Veggies',
      description:
          'A traditional sweet-and-sour soup with young tamarind leaves, pumpkin, yardlong beans and glutinous rice dumplings.',
      price: 6.25,
      tag: 'TRADITIONAL',
    ),
    _MenuItem(
      name: 'Kafe Dodob',
      imageUrl: 'assets/images/kafe-dobob.jpg',
      category: 'Drinks',
      description:
          'Slow-dripped Cambodian iced coffee, brewed dark and strong, poured over condensed milk and ice.',
      price: 2.50,
      tag: 'REFRESHING',
    ),
    _MenuItem(
      name: 'Tek Kompi',
      imageUrl: 'assets/images/tek-kompi.jpg',
      category: 'Drinks',
      description:
          'Chilled iced tea with a squeeze of lime — light, crisp and refreshing.',
      price: 2.00,
      tag: 'NEW',
    ),
    _MenuItem(
      name: 'Pisang Avey',
      imageUrl: 'assets/images/pisang-avey.jpg',
      category: 'Sweets',
      description:
          'Crispy fried banana fritters drizzled with palm sugar caramel and topped with a scoop of vanilla ice cream.',
      price: 3.00,
      tag: 'SWEET',
    ),
  ];

  List<_MenuItem> get _visibleItems {
    return _items.where((item) {
      final categoryMatches =
          _selectedCategory == 'All' || item.category == _selectedCategory;
      final queryMatches = item.name.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );
      return categoryMatches && queryMatches;
    }).toList();
  }

  int get _orderCount => _cart.values.fold(0, (total, count) => total + count);

  double get _orderTotal {
    return _items
        .where((item) => _cart.containsKey(item.name))
        .fold(0.0, (sum, item) => sum + item.price * _cart[item.name]!);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _changeQuantity(_MenuItem item, int delta) {
    setState(() {
      final next = (_cart[item.name] ?? 0) + delta;
      if (next <= 0) {
        _cart.remove(item.name);
      } else {
        _cart[item.name] = next;
      }
    });
  }

  void _addToOrder(_MenuItem item) {
    _changeQuantity(item, 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${item.name} added to your order'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _showOrder() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final lines = _items
                .where((item) => _cart.containsKey(item.name))
                .toList();

            void change(_MenuItem item, int delta) {
              _changeQuantity(item, delta);
              setSheetState(() {});
            }

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your order ($_orderCount)',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (lines.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'Your order is empty. Choose something delicious!',
                            style: TextStyle(color: _muted),
                          ),
                        ),
                      )
                    else ...[
                      for (final item in lines)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: _ink,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      '\$${item.price.toStringAsFixed(2)} each',
                                      style: const TextStyle(
                                        color: _muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Remove one',
                                icon: const Icon(Icons.remove_circle_outline),
                                onPressed: () => change(item, -1),
                              ),
                              Text(
                                '${_cart[item.name]}',
                                style: const TextStyle(
                                  color: _ink,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Add one',
                                icon: const Icon(Icons.add_circle_outline),
                                onPressed: () => change(item, 1),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '\$${_orderTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: _accent,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                          ),
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            setState(() => _cart.clear());
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Order sent to the kitchen. Enjoy your meal!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          child: const Text('Place order'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildSearch()),
            SliverToBoxAdapter(child: _buildPromo()),
            SliverToBoxAdapter(child: _buildCategories()),
            SliverToBoxAdapter(child: _buildSectionHeader()),
            _buildMenuList(),
            const SliverToBoxAdapter(child: SizedBox(height: 28)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 16, 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFE7EDE5),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.restaurant_menu_outlined, color: _accent),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _restaurantName,
                  style: TextStyle(
                    color: _accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Our menu',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          _headerButton(
            icon: Icons.receipt_long_outlined,
            tooltip: 'View your order',
            badge: _orderCount,
            onPressed: _showOrder,
          ),
        ],
      ),
    );
  }

  Widget _headerButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    int badge = 0,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: _ink,
        fixedSize: const Size(44, 44),
      ),
      icon: Badge(
        isLabelVisible: badge > 0,
        label: Text('$badge'),
        backgroundColor: _accent,
        child: Icon(icon, size: 21),
      ),
    );
  }

  Widget _buildSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value.trim()),
        decoration: InputDecoration(
          hintText: 'Search dishes',
          hintStyle: const TextStyle(color: _muted, fontSize: 14),
          prefixIcon: const Icon(Icons.search_rounded, color: _muted),
          suffixIcon: _searchQuery.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close, size: 19),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildPromo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        height: 150,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: const Color(0xFFE8EDE3),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Chef's seasonal menu",
              style: TextStyle(
                color: _ink,
                fontSize: 23,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 7),
            const Text(
              _tagline,
              style: TextStyle(color: _muted, fontSize: 12, height: 1.4),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => setState(() => _selectedCategory = 'All'),
              style: TextButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text('Browse the menu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 19, 20, 10),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = category == _selectedCategory;
          return ChoiceChip(
            label: Text(category),
            selected: selected,
            showCheckmark: false,
            onSelected: (_) => setState(() => _selectedCategory = category),
            labelStyle: TextStyle(
              color: selected ? Colors.white : _ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            selectedColor: _accent,
            backgroundColor: Colors.white,
            side: BorderSide.none,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _searchQuery.isNotEmpty
                  ? 'Search results'
                  : _selectedCategory == 'All'
                  ? 'Full menu'
                  : _selectedCategory,
              style: const TextStyle(
                color: _ink,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            '${_visibleItems.length} dishes',
            style: const TextStyle(color: _muted, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuList() {
    final items = _visibleItems;
    if (items.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              'No dishes found. Try another search.',
              style: TextStyle(color: _muted),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          final item = items[index];
          return _MenuItemTile(
            item: item,
            quantity: _cart[item.name] ?? 0,
            onAdd: () => _addToOrder(item),
            onRemove: () => _changeQuantity(item, -1),
          );
        }, childCount: items.length),
      ),
    );
  }
}

class _MenuItem {
  final String name;
  final String category;
  final String description;
  final double price;
  final String imageUrl;
  final String? tag;

  const _MenuItem({
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.tag,
  });
}

class _MenuItemTile extends StatelessWidget {
  final _MenuItem item;
  final int quantity;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  const _MenuItemTile({
    required this.item,
    required this.quantity,
    required this.onAdd,
    required this.onRemove,
  });

  static const _ink = Color(0xFF20231F);
  static const _muted = Color(0xFF777B74);
  static const _accent = Color(0xFF55745B);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: item.imageUrl.startsWith('assets/')
                ? Image.asset(
                    item.imageUrl,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 84,
                      height: 84,
                      color: const Color(0xFFECEDE8),
                      child: const Icon(Icons.restaurant, color: _muted),
                    ),
                  )
                : Image.network(
                    item.imageUrl,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 84,
                      height: 84,
                      color: const Color(0xFFECEDE8),
                      child: const Icon(Icons.restaurant, color: _muted),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.tag != null) ...[
                  Text(
                    item.tag!,
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  item.name,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: _muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          quantity == 0
              ? OutlinedButton(
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _accent,
                    side: const BorderSide(color: Color(0xFFDCE4DB)),
                    minimumSize: const Size(64, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Add',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                )
              : Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7EDE5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _stepperButton(Icons.remove, 'Remove one', onRemove),
                      Text(
                        '$quantity',
                        style: const TextStyle(
                          color: _ink,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      _stepperButton(Icons.add, 'Add one', onAdd),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 34, height: 34),
      icon: Icon(icon, size: 17, color: _accent),
    );
  }
}
