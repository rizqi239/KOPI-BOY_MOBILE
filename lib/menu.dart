import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

const menuCategories = ['Semua', 'Kopi', 'Non Kopi', 'Pastry'];

enum MenuPageDestination { order, management, payment, history }

class MenuPageResult {
  const MenuPageResult(this.destination);

  final MenuPageDestination destination;
}

final menuProducts = <MenuProduct>[
  const MenuProduct(
    name: 'Matcha Latte',
    price: 28000,
    category: 'Non Kopi',
    imageUrl:
        'https://images.unsplash.com/photo-1515823064-d6e0c04616a7'
        '?auto=format&fit=crop&w=700&q=85',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF68805A),
    background: Color(0xFFE6EBDD),
  ),
  const MenuProduct(
    name: 'Butter Scout',
    price: 22000,
    category: 'Kopi',
    imageUrl:
        'https://images.unsplash.com/photo-1461023058943-07fcbe16d735'
        '?auto=format&fit=crop&w=700&q=85',
    icon: Icons.coffee_rounded,
    color: Color(0xFF9B704E),
    background: Color(0xFFEDE3D5),
  ),
  const MenuProduct(
    name: 'Americano Arabica',
    price: 22000,
    category: 'Kopi',
    imageUrl:
        'https://images.unsplash.com/photo-1517701604599-bb29b565090c'
        '?auto=format&fit=crop&w=700&q=85',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF9A603D),
    background: Color(0xFFF1E2D4),
  ),
  const MenuProduct(
    name: 'Americano Robusta',
    price: 18000,
    category: 'Kopi',
    imageUrl:
        'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5'
        '?auto=format&fit=crop&w=700&q=85',
    icon: Icons.local_cafe_rounded,
    color: Color(0xFF9A603D),
    background: Color(0xFFF1E2D4),
  ),
  const MenuProduct(
    name: 'Butter Croissant',
    price: 18000,
    category: 'Pastry',
    imageUrl:
        'https://images.unsplash.com/photo-1555507036-ab1f4038808a'
        '?auto=format&fit=crop&w=700&q=85',
    icon: Icons.bakery_dining_rounded,
    color: Color(0xFFB77C3C),
    background: Color(0xFFF3E8D5),
  ),
];

class MenuProduct {
  const MenuProduct({
    required this.name,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.icon,
    required this.color,
    required this.background,
    this.imageBytes,
  });

  final String name;
  final int price;
  final String category;
  final String imageUrl;
  final IconData icon;
  final Color color;
  final Color background;
  final Uint8List? imageBytes;
}

class MenuPage extends StatefulWidget {
  const MenuPage({
    super.key,
    required this.onAddToOrder,
    this.canManageMenu = true,
  });

  final void Function(MenuProduct product, int quantity) onAddToOrder;
  final bool canManageMenu;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final _searchController = TextEditingController();
  final _workflowScrollController = ScrollController();
  final Map<MenuProduct, int> _quantities = {};
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  int _addedCount = 0;

  List<MenuProduct> get _filteredProducts {
    return menuProducts.where((product) {
      final matchesCategory =
          _selectedCategory == 'Semua' || product.category == _selectedCategory;
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _workflowScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      backgroundColor: const Color(0xFF21150F),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1445116572660-236099ec97a0'
              '?auto=format&fit=crop&w=2000&q=85',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF382518), Color(0xFF1E1712)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xFF21150F).withValues(alpha: 0.72),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(isMobile),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 12 : 28,
                      isMobile ? 18 : 28,
                      isMobile ? 12 : 28,
                      32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1200),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildPageTitle(isMobile),
                            const SizedBox(height: 18),
                            _buildCategories(isMobile),
                            const SizedBox(height: 14),
                            _buildSearchField(isMobile),
                            const SizedBox(height: 18),
                            _buildProductGrid(isMobile),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;
    final iconSize = isMobile ? 42.0 : 56.0;
    final brand = Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            color: const Color(0xFF4A2919),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.restaurant_menu_rounded,
            color: const Color(0xFFF7EEDC),
            size: isMobile ? 24 : 30,
          ),
        ),
        SizedBox(width: isMobile ? 10 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'KOPI-BOY',
                style: TextStyle(
                  color: const Color(0xFF4A2919),
                  fontSize: isMobile ? 19 : 25,
                  fontWeight: FontWeight.w900,
                  letterSpacing: isMobile ? 0.5 : 1,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'KOPI-BOY  —  POINT OF SALE',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF775C47),
                  fontSize: isMobile ? 8 : 10,
                  letterSpacing: isMobile ? 0.8 : 1.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final logoutButton = FilledButton(
      key: const ValueKey('menu-page-logout'),
      onPressed: () => Navigator.of(context).maybePop(),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF4A2919),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 12 : 24,
          vertical: isMobile ? 10 : 18,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(
        'Logout',
        style: TextStyle(
          fontSize: isMobile ? 12 : 15,
          fontWeight: FontWeight.w800,
        ),
      ),
    );

    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 14 : 32,
        isMobile ? 12 : 24,
        isMobile ? 14 : 32,
        isMobile ? 12 : 20,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF7EEDC),
        borderRadius: BorderRadius.circular(isMobile ? 18 : 26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: brand),
              SizedBox(width: isMobile ? 8 : 24),
              Tooltip(
                message: 'Lihat pesanan',
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: const ValueKey('menu-page-view-order'),
                    onTap: () => _navigateTo(MenuPageDestination.order),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9DCC6),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.shopping_bag_outlined,
                            color: Color(0xFF68472F),
                            size: 17,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_addedCount',
                            style: const TextStyle(
                              color: Color(0xFF68472F),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: isMobile ? 8 : 16),
              logoutButton,
            ],
          ),
          SizedBox(height: isMobile ? 14 : 26),
          _buildWorkflowNav(isCompact: !isDesktop),
        ],
      ),
    );
  }

  Widget _buildWorkflowNav({required bool isCompact}) {
    final steps = widget.canManageMenu
        ? const [
            'PEMESANAN',
            'MENU',
            'MANAJEMEN',
            'PEMBAYARAN',
            'RIWAYAT PESANAN',
          ]
        : const ['PEMESANAN', 'MENU', 'PEMBAYARAN'];

    Widget stepButton(String label) {
      final onTap = switch (label) {
        'PEMESANAN' => () => _navigateTo(MenuPageDestination.order),
        'MENU' => () => setState(() {
          _selectedCategory = 'Semua';
          _searchQuery = '';
          _searchController.clear();
        }),
        'MANAJEMEN' => () => _navigateTo(MenuPageDestination.management),
        'PEMBAYARAN' => () => _navigateTo(MenuPageDestination.payment),
        'RIWAYAT PESANAN' => () => _navigateTo(MenuPageDestination.history),
        _ => null,
      };
      return InkWell(
        key: label == 'PEMESANAN'
            ? const ValueKey('menu-page-back')
            : label == 'MENU'
            ? const ValueKey('menu-page-step-menu')
            : ValueKey('menu-page-step-${label.toLowerCase().replaceAll(' ', '-')}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: isCompact ? 16 : 20,
            vertical: isCompact ? 12 : 0,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF941F20),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF5C1514).withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      );
    }

    return Container(
      height: isCompact ? 58 : 64,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFFFCF8F0),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: const Color(0xFFE9DDC7)),
      ),
      child: Scrollbar(
        controller: _workflowScrollController,
        thumbVisibility: true,
        thickness: 4,
        radius: const Radius.circular(4),
        child: ListView.separated(
          key: const ValueKey('menu-page-workflow-navigation'),
          controller: _workflowScrollController,
          padding: const EdgeInsets.only(bottom: 6),
          scrollDirection: Axis.horizontal,
          itemCount: steps.length,
          separatorBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 6 : 8),
            child: const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF8A7562),
            ),
          ),
          itemBuilder: (context, index) => stepButton(steps[index]),
        ),
      ),
    );
  }

  Widget _buildPageTitle(bool isMobile) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Daftar Menu',
          style: TextStyle(
            color: const Color(0xFFF7EEDC),
            fontSize: isMobile ? 22 : 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Pilih minuman dan pastry favoritmu.',
          style: TextStyle(color: Color(0xFFE7D8C8), fontSize: 13),
        ),
      ],
    );
    final createButton = FilledButton.icon(
      key: const ValueKey('create-menu-button'),
      onPressed: _createProduct,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Tambah menu'),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF784326),
        foregroundColor: Colors.white,
      ),
    );

    if (!widget.canManageMenu) return title;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          title,
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerRight, child: createButton),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: title),
        const SizedBox(width: 16),
        createButton,
      ],
    );
  }

  Widget _buildCategories(bool isMobile) {
    return SizedBox(
      height: isMobile ? 44 : 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: menuCategories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = menuCategories[index];
          final isSelected = category == _selectedCategory;
          return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            onSelected: (_) => setState(() => _selectedCategory = category),
            showCheckmark: false,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 10 : 14,
              vertical: isMobile ? 5 : 8,
            ),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : const Color(0xFF4C382A),
              fontSize: isMobile ? 12 : 13,
              fontWeight: FontWeight.w800,
            ),
            selectedColor: const Color(0xFF784326),
            backgroundColor: const Color(0xFFF7EEDC),
            side: BorderSide(
              color: isSelected
                  ? const Color(0xFFD19A69)
                  : const Color(0xFFF7EEDC),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchField(bool isMobile) {
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value.trim()),
      decoration: InputDecoration(
        hintText: 'Cari menu favorit...',
        hintStyle: const TextStyle(color: Color(0xFFAAA19A)),
        prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF9A603D)),
        filled: true,
        fillColor: const Color(0xFFFFFEFC),
        contentPadding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE5D9C9), width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFC67F3E), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildProductGrid(bool isMobile) {
    final products = _filteredProducts;
    if (products.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Text(
            'Menu tidak ditemukan.',
            style: TextStyle(color: Color(0xFFF7EEDC)),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 900
            ? 4
            : (width >= 650 ? 3 : (width >= 420 ? 2 : 1));
        const spacing = 12.0;
        final cardWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final product in products)
              SizedBox(
                width: cardWidth,
                height: isMobile ? 166 : 330,
                child: _buildProductCard(product, isMobile),
              ),
          ],
        );
      },
    );
  }

  Widget _buildProductCard(MenuProduct product, bool isMobile) {
    final selectedQuantity = _quantities[product] ?? 1;
    final image = _buildProductImage(product);

    final details = Padding(
      padding: EdgeInsets.all(isMobile ? 10 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF30231D),
                    fontSize: isMobile ? 13 : 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (widget.canManageMenu) _buildProductActions(product),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            product.category,
            style: TextStyle(
              color: product.color,
              fontSize: isMobile ? 10 : 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _formatRupiah(product.price),
            style: TextStyle(
              color: const Color(0xFF503829),
              fontSize: isMobile ? 14 : 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(child: _buildQuantityControl(product, selectedQuantity)),
              const SizedBox(width: 6),
              Expanded(child: _buildAddButton(product)),
            ],
          ),
          SizedBox(
            height: isMobile ? 22 : 28,
            child: Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _addToOrder(product),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF805A3D),
                  padding: EdgeInsets.zero,
                  textStyle: TextStyle(
                    fontSize: isMobile ? 9 : 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('Pesan langsung'),
              ),
            ),
          ),
        ],
      ),
    );

    return InkWell(
      key: ValueKey('menu-page-product-${product.name}'),
      onTap: () => _addToOrder(product),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAF0),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE9DDCC)),
        ),
        clipBehavior: Clip.antiAlias,
        child: isMobile
            ? Row(
                children: [
                  SizedBox(
                    width: MediaQuery.sizeOf(context).width < 360 ? 82 : 100,
                    height: double.infinity,
                    child: image,
                  ),
                  Expanded(child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: image),
                  Expanded(flex: 2, child: details),
                ],
              ),
      ),
    );
  }

  Widget _buildQuantityControl(MenuProduct product, int quantity) {
    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF0E6D7),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFFE5D7C5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _quantityButton(
            icon: Icons.remove_rounded,
            onPressed: () => _changeQuantity(product, quantity - 1),
          ),
          Text(
            '$quantity',
            style: const TextStyle(
              color: Color(0xFF473529),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          _quantityButton(
            icon: Icons.add_rounded,
            onPressed: () => _changeQuantity(product, quantity + 1),
          ),
        ],
      ),
    );
  }

  Widget _buildFallbackImage(MenuProduct product) {
    return ColoredBox(
      color: product.background,
      child: Center(child: Icon(product.icon, color: product.color, size: 42)),
    );
  }

  Widget _buildProductImage(MenuProduct product) {
    if (product.imageBytes case final bytes?) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _buildFallbackImage(product),
      );
    }
    if (product.imageUrl.isEmpty) return _buildFallbackImage(product);
    return Image.network(
      product.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => _buildFallbackImage(product),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      child: SizedBox(
        width: 24,
        height: 34,
        child: Icon(icon, size: 16, color: const Color(0xFF67462F)),
      ),
    );
  }

  Widget _buildAddButton(MenuProduct product) {
    return SizedBox(
      height: 38,
      child: FilledButton(
        onPressed: () => _addToOrder(product),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF56331F),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
        child: const Text(
          'Tambahkan',
          maxLines: 1,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _buildProductActions(MenuProduct product) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: ValueKey('edit-menu-${product.name}'),
          tooltip: 'Edit ${product.name}',
          onPressed: () => _editProduct(product),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 30, height: 30),
          padding: EdgeInsets.zero,
          icon: const Icon(
            Icons.edit_outlined,
            size: 16,
            color: Color(0xFF805A3D),
          ),
        ),
        IconButton(
          key: ValueKey('delete-menu-${product.name}'),
          tooltip: 'Hapus ${product.name}',
          onPressed: () => _deleteProduct(product),
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints.tightFor(width: 30, height: 30),
          padding: EdgeInsets.zero,
          icon: const Icon(
            Icons.delete_outline_rounded,
            size: 17,
            color: Color(0xFFB34336),
          ),
        ),
      ],
    );
  }

  void _changeQuantity(MenuProduct product, int quantity) {
    setState(() => _quantities[product] = quantity.clamp(1, 99).toInt());
  }

  void _addToOrder(MenuProduct product) {
    final quantity = _quantities[product] ?? 1;
    widget.onAddToOrder(product, quantity);
    setState(() => _addedCount += quantity);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$quantity ${product.name} ditambahkan ke order.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigateTo(MenuPageDestination destination) {
    Navigator.of(context).pop(MenuPageResult(destination));
  }

  Future<void> _createProduct() async {
    if (!widget.canManageMenu) return;

    final product = await _showProductDialog();
    if (product == null || !mounted) return;

    setState(() => menuProducts.add(product));
  }

  Future<void> _editProduct(MenuProduct product) async {
    if (!widget.canManageMenu) return;

    final updatedProduct = await _showProductDialog(product: product);
    if (updatedProduct == null || !mounted) return;

    final index = menuProducts.indexOf(product);
    if (index < 0) return;

    setState(() {
      menuProducts[index] = updatedProduct;
      final quantity = _quantities.remove(product);
      if (quantity != null) _quantities[updatedProduct] = quantity;
    });
  }

  Future<MenuProduct?> _showProductDialog({MenuProduct? product}) {
    final size = MediaQuery.sizeOf(context);
    final useBottomSheet = size.width < 600 || size.height < 540;
    if (!useBottomSheet) {
      return showDialog<MenuProduct>(
        context: context,
        builder: (_) => _MenuProductDialog(product: product),
      );
    }

    return showModalBottomSheet<MenuProduct>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 180),
        reverseDuration: Duration(milliseconds: 150),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: _MenuProductDialog(product: product, useBottomSheet: true),
      ),
    );
  }

  Future<void> _deleteProduct(MenuProduct product) async {
    if (!widget.canManageMenu) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus menu?'),
        content: Text('Menu "${product.name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: ValueKey('confirm-delete-menu-${product.name}'),
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB34336),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() {
      menuProducts.remove(product);
      _quantities.remove(product);
    });
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp$formatted';
  }
}

class _MenuProductDialog extends StatefulWidget {
  const _MenuProductDialog({this.product, this.useBottomSheet = false});

  final MenuProduct? product;
  final bool useBottomSheet;

  @override
  State<_MenuProductDialog> createState() => _MenuProductDialogState();
}

class _MenuProductDialogState extends State<_MenuProductDialog> {
  final _formKey = GlobalKey<FormState>();
  Uint8List? _imageBytes;
  String? _selectedImageName;
  String? _imagePickerError;
  bool _isPickingImage = false;

  bool get _useMobileGallery =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  late final _nameController = TextEditingController(
    text: widget.product?.name ?? '',
  );
  late final _priceController = TextEditingController(
    text: widget.product?.price.toString() ?? '',
  );
  late final _imageUrlController = TextEditingController(
    text: widget.product?.imageUrl ?? '',
  );
  late String _category = widget.product?.category ?? 'Kopi';

  @override
  void initState() {
    super.initState();
    _imageBytes = widget.product?.imageBytes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.product != null;
    if (widget.useBottomSheet) {
      return _buildBottomSheet(context, isEditing);
    }

    return AlertDialog(
      title: Text(isEditing ? 'Edit menu' : 'Tambah menu'),
      content: SizedBox(width: 420, child: _buildForm()),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        _buildSaveButton(),
      ],
    );
  }

  Widget _buildBottomSheet(BuildContext context, bool isEditing) {
    return Material(
      color: const Color(0xFFFFFAF0),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(top: 10, bottom: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFC9B9A6),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        isEditing ? 'Edit menu' : 'Tambah menu',
                        style: const TextStyle(
                          color: Color(0xFF39291F),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              Flexible(child: _buildForm()),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _buildSaveButton()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const ValueKey('menu-product-name-field'),
              controller: _nameController,
              autofocus: !widget.useBottomSheet,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama menu'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama menu wajib diisi.'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('menu-product-price-field'),
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga (Rp)'),
              validator: (value) {
                final price = int.tryParse(value?.trim() ?? '');
                if (price == null || price <= 0) {
                  return 'Masukkan harga yang valid.';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const ValueKey('menu-product-category-field'),
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: menuCategories
                  .where((category) => category != 'Semua')
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            _buildImagePicker(),
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('menu-product-image-field'),
              controller: _imageUrlController,
              keyboardType: TextInputType.url,
              onChanged: (value) {
                if (value.trim().isNotEmpty && _imageBytes != null) {
                  setState(() {
                    _imageBytes = null;
                    _selectedImageName = null;
                  });
                }
              },
              decoration: const InputDecoration(
                labelText: 'Atau masukkan URL gambar',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaveButton() {
    return FilledButton(
      key: const ValueKey('save-menu-product-button'),
      onPressed: _save,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFF784326),
        foregroundColor: Colors.white,
      ),
      child: const Text('Simpan'),
    );
  }

  Widget _buildImagePicker() {
    final imageBytes = _imageBytes;
    final imageUrl = _imageUrlController.text.trim();
    final preview = imageBytes != null
        ? Image.memory(
            imageBytes,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildImagePlaceholder(),
          )
        : imageUrl.isNotEmpty
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _buildImagePlaceholder(),
          )
        : _buildImagePlaceholder();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Gambar produk',
            style: TextStyle(
              color: Color(0xFF554536),
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(height: 140, child: preview),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const ValueKey('upload-menu-image-button'),
          onPressed: _isPickingImage ? null : _pickProductImage,
          icon: _isPickingImage
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.upload_file_rounded),
          label: Text(
            _isPickingImage
                ? 'Memilih gambar...'
                : imageBytes == null
                ? _useMobileGallery
                      ? 'Pilih dari galeri'
                      : 'Pilih gambar dari perangkat'
                : 'Ganti gambar',
          ),
        ),
        if (_selectedImageName case final name?) ...[
          const SizedBox(height: 4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: Color(0xFF766555)),
          ),
        ],
        if (_imagePickerError case final error?) ...[
          const SizedBox(height: 4),
          Text(
            error,
            style: const TextStyle(color: Color(0xFFB34336), fontSize: 12),
          ),
        ],
      ],
    );
  }

  Widget _buildImagePlaceholder() {
    return const ColoredBox(
      color: Color(0xFFEDE3D5),
      child: Center(
        child: Icon(Icons.image_outlined, size: 40, color: Color(0xFF9B704E)),
      ),
    );
  }

  Future<void> _pickProductImage() async {
    setState(() {
      _isPickingImage = true;
      _imagePickerError = null;
    });

    try {
      late final Uint8List bytes;
      late final String imageName;
      if (_useMobileGallery) {
        final image = await ImagePicker().pickImage(
          source: ImageSource.gallery,
        );
        if (image == null || !mounted) return;
        bytes = await image.readAsBytes();
        imageName = image.name;
      } else {
        final file = await FilePicker.pickFile(type: FileType.image);
        if (file == null || !mounted) return;
        bytes = await file.readAsBytes();
        imageName = file.name;
      }
      if (!mounted) return;
      if (bytes.isEmpty) {
        setState(() {
          _imagePickerError =
              'Gambar tidak dapat dibaca. Coba pilih file lain.';
        });
        return;
      }

      setState(() {
        _imageBytes = bytes;
        _selectedImageName = imageName;
        _imageUrlController.clear();
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _imagePickerError =
            'Gagal membuka gambar: ${error.message ?? error.code}';
      });
    } finally {
      if (mounted) setState(() => _isPickingImage = false);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final previousProduct = widget.product;
    final appearance = _appearanceFor(_category);
    Navigator.pop(
      context,
      MenuProduct(
        name: _nameController.text.trim(),
        price: int.parse(_priceController.text.trim()),
        category: _category,
        imageUrl: _imageUrlController.text.trim(),
        imageBytes: _imageBytes,
        icon: previousProduct?.category == _category
            ? previousProduct!.icon
            : appearance.icon,
        color: previousProduct?.category == _category
            ? previousProduct!.color
            : appearance.color,
        background: previousProduct?.category == _category
            ? previousProduct!.background
            : appearance.background,
      ),
    );
  }

  ({IconData icon, Color color, Color background}) _appearanceFor(
    String category,
  ) {
    return switch (category) {
      'Non Kopi' => (
        icon: Icons.local_cafe_rounded,
        color: const Color(0xFF68805A),
        background: const Color(0xFFE6EBDD),
      ),
      'Pastry' => (
        icon: Icons.bakery_dining_rounded,
        color: const Color(0xFFB77C3C),
        background: const Color(0xFFF3E8D5),
      ),
      _ => (
        icon: Icons.coffee_rounded,
        color: const Color(0xFF9B704E),
        background: const Color(0xFFEDE3D5),
      ),
    };
  }
}
