import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'Login.dart' show LoginPage;
import 'auth_service.dart';
import 'manajemen.dart';
import 'menu.dart'
    show
        MenuPage,
        MenuPageDestination,
        MenuPageResult,
        MenuProduct,
        menuCategories,
        menuProducts;
import 'pembayaran.dart'
    show
        PaymentCompletedResult,
        PaymentDestination,
        PaymentNavigationResult,
        PaymentResult,
        PembayaranItem,
        PembayaranPage;
import 'riwayat%20pesanan.dart'
    show HistoryDestination, HistoryNavigationResult, RiwayatPesananPage;

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    this.userName = 'Rizqi',
    this.role = UserRole.customer,
    this.authService,
  });

  final String userName;
  final UserRole role;
  final AuthService? authService;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver {
  bool get _isAdmin => widget.role == UserRole.admin;

  static const _categories = menuCategories;
  static const _savedOrderKey = 'dashboard_order_draft_v1';
  final _searchController = TextEditingController();
  final _workflowScrollController = ScrollController();
  final _orderPanelKey = GlobalKey();
  final Map<MenuProduct, int> _selectedQuantities = {};
  final Map<MenuProduct, int> _cartItems = {};
  String _selectedCategory = 'Semua';
  String _searchQuery = '';
  late final Future<void> _restoreOrderTask;
  bool _hasRestoredOrder = false;
  bool _isProcessingOrder = false;

  List<MenuProduct> get _menu => menuProducts;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restoreOrderTask = _restoreOrder();
  }

  int get _cartCount =>
      _cartItems.values.fold(0, (total, quantity) => total + quantity);

  int get _cartTotal => _cartItems.entries.fold(
    0,
    (total, entry) => total + entry.key.price * entry.value,
  );

  List<MenuProduct> get _filteredMenu {
    return _menu.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final query = _searchQuery.toLowerCase();
      final matchesSearch =
          item.name.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _searchController.dispose();
    _workflowScrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(_persistOrder());
    }
  }

  Future<void> _logout() async {
    try {
      await (widget.authService ?? FirebaseAuthService()).signOut();
    } on AuthFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => LoginPage(authService: widget.authService),
      ),
      (_) => false,
    );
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
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 10 : 16),
              child: Column(
                children: [
                  _buildHeader(isMobile: isMobile),
                  SizedBox(height: isMobile ? 12 : 18),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 1000) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                flex: 68,
                                child: _buildMenuPanel(isWide: true),
                              ),
                              const SizedBox(width: 22),
                              Expanded(
                                flex: 32,
                                child: KeyedSubtree(
                                  key: _orderPanelKey,
                                  child: _buildOrderPanel(),
                                ),
                              ),
                            ],
                          );
                        }

                        return SingleChildScrollView(
                          child: Column(
                            children: [
                              _buildMenuPanel(isWide: false),
                              const SizedBox(height: 14),
                              SizedBox(
                                key: _orderPanelKey,
                                height: isMobile ? 420 : 500,
                                child: _buildOrderPanel(),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader({required bool isMobile}) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 1000;
    final iconSize = isMobile ? 42.0 : 56.0;
    final brand = Row(
      children: [
        Container(
          width: iconSize,
          height: iconSize,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/kopi_boy_logo.jpg',
            fit: BoxFit.cover,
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
      onPressed: _logout,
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
    final steps = _isAdmin
        ? const [
            'PEMESANAN',
            'MENU',
            'MANAJEMEN',
            'PEMBAYARAN',
            'RIWAYAT PESANAN',
          ]
        : const ['PEMESANAN', 'MENU', 'PEMBAYARAN'];

    Widget stepButton(String label) {
      return InkWell(
        key: switch (label) {
          'MENU' => const ValueKey('workflow-step-menu'),
          'MANAJEMEN' => const ValueKey('workflow-step-management'),
          'PEMBAYARAN' => const ValueKey('workflow-step-payment'),
          'RIWAYAT PESANAN' => const ValueKey('workflow-step-history'),
          _ => null,
        },
        onTap: switch (label) {
          'MENU' => _openMenuPage,
          'MANAJEMEN' => _openManagementPage,
          'PEMBAYARAN' => _openPaymentPage,
          'RIWAYAT PESANAN' => _openHistoryPage,
          _ => null,
        },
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

    final decoration = BoxDecoration(
      color: const Color(0xFFFCF8F0),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: const Color(0xFFE9DDC7)),
    );
    return Container(
      height: isCompact ? 58 : 64,
      padding: const EdgeInsets.all(6),
      decoration: decoration,
      child: Scrollbar(
        controller: _workflowScrollController,
        thumbVisibility: true,
        thickness: 4,
        radius: const Radius.circular(4),
        child: ListView.separated(
          key: const ValueKey('workflow-navigation'),
          controller: _workflowScrollController,
          padding: const EdgeInsets.only(bottom: 6),
          scrollDirection: Axis.horizontal,
          itemCount: steps.length,
          separatorBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: isCompact ? 6 : 8),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: isCompact ? 14 : 17,
              color: const Color(0xFF9A8069),
            ),
          ),
          itemBuilder: (context, index) => stepButton(steps[index]),
        ),
      ),
    );
  }

  Widget _buildMenuPanel({required bool isWide}) {
    final filters = _buildCategories();
    final showing = _buildShowingIndicator();
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWide)
          Row(
            children: [
              Expanded(child: filters),
              const SizedBox(width: 12),
              showing,
            ],
          )
        else ...[
          filters,
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: showing),
        ],
        const SizedBox(height: 16),
        _buildSearchField(),
        const SizedBox(height: 16),
        _buildMenuGrid(),
      ],
    );
    return isWide ? SingleChildScrollView(child: content) : content;
  }

  Widget _buildCategories() {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return SizedBox(
      height: isMobile ? 46 : 54,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (context, index) =>
            SizedBox(width: isMobile ? 8 : 10),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = category == _selectedCategory;
          return ChoiceChip(
            label: Text(category),
            selected: selected,
            onSelected: (_) => setState(() => _selectedCategory = category),
            showCheckmark: false,
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 15,
              vertical: isMobile ? 6 : 10,
            ),
            labelStyle: TextStyle(
              color: selected ? Colors.white : const Color(0xFF4C382A),
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w800,
            ),
            selectedColor: const Color(0xFF784326),
            backgroundColor: const Color(0xFFF7EEDC),
            side: BorderSide(
              color: selected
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

  Widget _buildShowingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
      decoration: BoxDecoration(
        color: const Color(0xFF291B14).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF6E5746)),
      ),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            color: Color(0xFFF7EEDC),
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          children: [
            const TextSpan(text: 'Menampilkan:  '),
            TextSpan(
              text: _selectedCategory,
              style: const TextStyle(color: Color(0xFFF1BE83)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    final isMobile = MediaQuery.sizeOf(context).width < 600;
    return TextField(
      controller: _searchController,
      onChanged: (value) => setState(() => _searchQuery = value.trim()),
      style: TextStyle(
        color: const Color(0xFF39291F),
        fontSize: isMobile ? 14 : 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: 'Cari menu favorit pelanggan...',
        hintStyle: TextStyle(
          color: const Color(0xFFAAA19A),
          fontSize: isMobile ? 14 : 16,
          fontWeight: FontWeight.w600,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: Color(0xFF9A603D),
          size: 25,
        ),
        filled: true,
        fillColor: const Color(0xFFFFFEFC),
        contentPadding: EdgeInsets.symmetric(vertical: isMobile ? 16 : 25),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFE5D9C9), width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFC67F3E), width: 2),
        ),
      ),
    );
  }

  Widget _buildOrderPanel() {
    final hasOrder = _cartItems.isNotEmpty;
    final isNarrow = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(isNarrow ? 16 : 24),
      decoration: BoxDecoration(
        color: const Color(0xFFF7EEDC),
        borderRadius: BorderRadius.circular(isNarrow ? 20 : 24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isNarrow)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderTitle(isNarrow: true),
                const SizedBox(height: 10),
                _buildOrderType(),
              ],
            )
          else
            Row(
              children: [
                Expanded(child: _buildOrderTitle(isNarrow: false)),
                _buildOrderType(),
              ],
            ),
          SizedBox(height: isNarrow ? 4 : 8),
          _buildResetButton(hasOrder: hasOrder),
          SizedBox(height: isNarrow ? 6 : 8),
          const Divider(color: Color(0xFFE5D9C9), height: 1),
          Expanded(
            child: hasOrder
                ? ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    itemCount: _cartItems.length,
                    separatorBuilder: (context, index) =>
                        const Divider(color: Color(0xFFE9DDCC), height: 20),
                    itemBuilder: (context, index) {
                      final entry = _cartItems.entries.elementAt(index);
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.key.name,
                                  style: const TextStyle(
                                    color: Color(0xFF39291F),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${entry.value} x ${_formatRupiah(entry.key.price)}',
                                  style: const TextStyle(
                                    color: Color(0xFF877361),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            _formatRupiah(entry.key.price * entry.value),
                            style: const TextStyle(
                              color: Color(0xFF39291F),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      );
                    },
                  )
                : const Center(
                    child: Text(
                      'BELUM ADA PESANAN',
                      style: TextStyle(
                        color: Color(0xFFA39483),
                        fontSize: 12,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
          ),
          const Divider(color: Color(0xFFE5D9C9), height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(
                      color: Color(0xFF554536),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  _formatRupiah(_cartTotal),
                  style: const TextStyle(
                    color: Color(0xFF39291F),
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: isNarrow ? 58 : 76,
            child: FilledButton(
              key: const ValueKey('process-order-button'),
              onPressed: hasOrder && !_isProcessingOrder
                  ? _openPaymentPage
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF128A66),
                disabledBackgroundColor: const Color(0xFF128A66),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: Text(
                _isProcessingOrder ? 'MENYIMPAN...' : 'PROSES KE\nBARISTA',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isNarrow ? 13 : 16,
                  letterSpacing: 1,
                  height: 1.3,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          SizedBox(height: isNarrow ? 8 : 12),
          SizedBox(
            height: isNarrow ? 52 : 66,
            child: FilledButton(
              onPressed: hasOrder ? _sendOrder : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF20CE66),
                disabledBackgroundColor: const Color(0xFF20CE66),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.9),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
              child: Text(
                'WHATSAPP',
                style: TextStyle(
                  fontSize: isNarrow ? 13 : 15,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTitle({required bool isNarrow}) {
    return Text(
      'Ringkasan Order',
      style: TextStyle(
        color: const Color(0xFF30231D),
        fontSize: isNarrow ? 18 : 21,
        fontWeight: FontWeight.w900,
      ),
    );
  }

  Widget _buildOrderType() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE9DCC6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Text(
        'MEJA: TAKE AWAY',
        style: TextStyle(
          color: Color(0xFF725A44),
          fontSize: 9,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildResetButton({required bool hasOrder}) {
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        height: 32,
        child: TextButton.icon(
          key: const ValueKey('reset-order-button'),
          onPressed: hasOrder ? _resetOrder : null,
          icon: const Icon(Icons.restart_alt_rounded, size: 17),
          label: const Text('Reset pembelanjaan'),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF805A3D),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            textStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuGrid() {
    final items = _filteredMenu;
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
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
        final isMobile = MediaQuery.sizeOf(context).width < 600;
        final columns = width >= 900
            ? 4
            : (width >= 700 ? 3 : (width >= 500 ? 2 : 1));
        const spacing = 14.0;
        final cardWidth = (width - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in items)
              SizedBox(
                width: cardWidth,
                height: isMobile ? 174 : 370,
                child: isMobile
                    ? _buildMobileMenuCard(item)
                    : _buildMenuCard(item),
              ),
          ],
        );
      },
    );
  }

  Widget _buildMobileMenuCard(MenuProduct item) {
    final imageWidth = MediaQuery.sizeOf(context).width < 360 ? 90.0 : 106.0;
    return InkWell(
      key: ValueKey('product-card-${item.name}'),
      onTap: () => _addToCart(item),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAF0),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFE9DDCC)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: imageWidth,
              height: double.infinity,
              child: _buildProductImage(item),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 9, 10, 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF30231D),
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.category,
                      style: TextStyle(
                        color: item.color,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _formatRupiah(item.price),
                      style: const TextStyle(
                        color: Color(0xFF503829),
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(child: _buildQuantityControl(item)),
                        const SizedBox(width: 6),
                        Expanded(child: _buildAddButton(item)),
                      ],
                    ),
                    SizedBox(
                      height: 24,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _addToCart(item),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF805A3D),
                            padding: EdgeInsets.zero,
                            textStyle: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          child: const Text('Pesan langsung'),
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

  Widget _buildProductImage(MenuProduct item) {
    if (item.imageBytes case final bytes?) {
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => ColoredBox(
          color: item.background,
          child: Center(child: Icon(item.icon, size: 46, color: item.color)),
        ),
      );
    }
    if (item.imageUrl.isEmpty) {
      return ColoredBox(
        color: item.background,
        child: Center(child: Icon(item.icon, size: 46, color: item.color)),
      );
    }
    return Image.network(
      item.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => ColoredBox(
        color: item.background,
        child: Center(child: Icon(item.icon, size: 46, color: item.color)),
      ),
    );
  }

  Widget _buildMenuCard(MenuProduct item) {
    return InkWell(
      key: ValueKey('product-card-${item.name}'),
      onTap: () => _addToCart(item),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAF0),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFFE9DDCC)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: Container(
                width: double.infinity,
                color: item.background,
                child: Stack(
                  children: [Positioned.fill(child: _buildProductImage(item))],
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF30231D),
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.category,
                      style: TextStyle(
                        color: item.color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _formatRupiah(item.price),
                      style: const TextStyle(
                        color: Color(0xFF503829),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(child: _buildQuantityControl(item)),
                        const SizedBox(width: 6),
                        Expanded(child: _buildAddButton(item)),
                      ],
                    ),
                    SizedBox(
                      height: 30,
                      child: TextButton(
                        onPressed: () => _addToCart(item),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF805A3D),
                          padding: EdgeInsets.zero,
                          textStyle: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        child: const Text('Pesan langsung'),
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

  Widget _buildQuantityControl(MenuProduct item) {
    final quantity = _selectedQuantities[item] ?? 1;
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF0E6D7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5D7C5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _quantityButton(
            icon: Icons.remove_rounded,
            onPressed: () => _changeQuantity(item, quantity - 1),
          ),
          Text(
            '$quantity',
            style: const TextStyle(
              color: Color(0xFF473529),
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          _quantityButton(
            icon: Icons.add_rounded,
            onPressed: () => _changeQuantity(item, quantity + 1),
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 26,
        height: 36,
        child: Icon(icon, size: 17, color: const Color(0xFF67462F)),
      ),
    );
  }

  Widget _buildAddButton(MenuProduct item) {
    return SizedBox(
      height: 40,
      child: FilledButton(
        onPressed: () => _addToCart(item),
        style: FilledButton.styleFrom(
          backgroundColor: const Color(0xFF56331F),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text(
          'Tambahkan',
          maxLines: 1,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp$formatted';
  }

  void _changeQuantity(MenuProduct item, int quantity) {
    setState(() => _selectedQuantities[item] = quantity.clamp(1, 99).toInt());
  }

  void _addToCart(MenuProduct item) {
    final quantity = _selectedQuantities[item] ?? 1;
    setState(() => _cartItems[item] = (_cartItems[item] ?? 0) + quantity);
    unawaited(_persistOrder());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$quantity ${item.name} ditambahkan ke order.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _processOrder({required String paymentMethod}) async {
    if (_isProcessingOrder || _cartItems.isEmpty) return;

    final itemCount = _cartCount;
    final items = _cartItems.entries
        .map(
          (entry) => SalesLineItem(
            name: entry.key.name,
            price: entry.key.price,
            quantity: entry.value,
          ),
        )
        .toList();
    setState(() => _isProcessingOrder = true);

    try {
      final saved = await SalesStore.recordSale(
        items,
        paymentMethod: paymentMethod,
      );
      if (!mounted) return;
      if (!saved) {
        _showOrderStorageError(
          'Transaksi gagal disimpan; pesanan belum dihapus.',
        );
        return;
      }

      setState(() {
        _cartItems.clear();
        _selectedQuantities.clear();
      });
      await _persistOrder();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$itemCount item diproses dan dicatat ke laporan.'),
        ),
      );
    } on FormatException catch (error) {
      _showOrderStorageError(
        'Transaksi gagal dicatat: data laporan tidak valid (${error.message}).',
      );
    } on PlatformException catch (error) {
      _showOrderStorageError(
        'Transaksi gagal dicatat: ${error.message ?? error.code}.',
      );
    } on MissingPluginException catch (error) {
      _showOrderStorageError(
        'Penyimpanan transaksi tidak tersedia: ${error.message}.',
      );
    } finally {
      if (mounted) setState(() => _isProcessingOrder = false);
    }
  }

  Future<void> _sendOrder() async {
    if (_cartItems.isEmpty) return;

    final items = _cartItems.entries
        .map(
          (entry) =>
              '${entry.value}x ${entry.key.name} - ${_formatRupiah(entry.key.price * entry.value)}',
        )
        .join('\n');
    final message =
        'Halo KOPI-BOY, saya ingin memesan:\n\n'
        '$items\n\n'
        'Total: ${_formatRupiah(_cartTotal)}';

    var phone = '085888475437';
    phone = phone.replaceAll(RegExp(r'\D'), '');
    if (phone.startsWith('0')) {
      phone = '62${phone.substring(1)}';
    }

    final uri = Uri.parse(
      'https://wa.me/$phone?text=${Uri.encodeComponent(message)}',
    );

    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('WhatsApp tidak dapat dibuka.')),
      );
    }
  }

  void _resetOrder() {
    if (_cartItems.isEmpty) return;

    setState(() {
      _cartItems.clear();
      _selectedQuantities.clear();
    });
    unawaited(_persistOrder());
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pembelanjaan berhasil direset.')),
    );
  }

  Future<void> _openMenuPage() async {
    final result = await Navigator.of(context).push<MenuPageResult>(
      PageRouteBuilder<MenuPageResult>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) =>
            MenuPage(onAddToOrder: _addFromMenuPage, canManageMenu: _isAdmin),
      ),
    );
    if (!mounted || result == null) return;

    if (result.destination != MenuPageDestination.order) {
      switch (result.destination) {
        case MenuPageDestination.order:
          break;
        case MenuPageDestination.management:
          await _openManagementPage();
          return;
        case MenuPageDestination.payment:
          await _openPaymentPage();
          return;
        case MenuPageDestination.history:
          await _openHistoryPage();
          return;
      }
    }

    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final orderContext = _orderPanelKey.currentContext;
      if (orderContext == null) return;
      Scrollable.ensureVisible(
        orderContext,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _openManagementPage() async {
    if (!_isAdmin) return;

    final result = await Navigator.of(context).push<ManagementNavigationResult>(
      PageRouteBuilder<ManagementNavigationResult>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const ManajemenPage(),
      ),
    );
    if (!mounted || result == null) return;

    switch (result.destination) {
      case ManagementDestination.menu:
        await _openMenuPage();
        break;
      case ManagementDestination.payment:
        await _openPaymentPage();
        break;
      case ManagementDestination.history:
        await _openHistoryPage();
        break;
    }
  }

  Future<void> _openHistoryPage() async {
    if (!_isAdmin) return;

    final result = await Navigator.of(context).push<HistoryNavigationResult>(
      PageRouteBuilder<HistoryNavigationResult>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => const RiwayatPesananPage(),
      ),
    );
    if (!mounted || result == null) return;

    switch (result.destination) {
      case HistoryDestination.menu:
        await _openMenuPage();
        break;
      case HistoryDestination.management:
        await _openManagementPage();
        break;
      case HistoryDestination.payment:
        await _openPaymentPage();
        break;
    }
  }

  Future<void> _openPaymentPage() async {
    final paymentResult = await Navigator.of(context).push<PaymentResult>(
      PageRouteBuilder<PaymentResult>(
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (_, _, _) => PembayaranPage(
          isAdmin: _isAdmin,
          items: _cartItems.entries
              .map(
                (entry) => PembayaranItem(
                  name: entry.key.name,
                  price: entry.key.price,
                  quantity: entry.value,
                ),
              )
              .toList(),
        ),
      ),
    );
    if (!mounted || paymentResult == null) return;
    if (paymentResult is PaymentCompletedResult) {
      await _processOrder(paymentMethod: paymentResult.method);
      return;
    }

    if (paymentResult is PaymentNavigationResult) {
      switch (paymentResult.destination) {
        case PaymentDestination.menu:
          await _openMenuPage();
          break;
        case PaymentDestination.management:
          await _openManagementPage();
          break;
        case PaymentDestination.history:
          await _openHistoryPage();
          break;
      }
    }
  }

  void _addFromMenuPage(MenuProduct product, int quantity) {
    setState(() {
      _cartItems[product] = (_cartItems[product] ?? 0) + quantity;
    });
    unawaited(_persistOrder());
  }

  Future<void> _restoreOrder() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encodedOrder = preferences.getString(_savedOrderKey);
      if (encodedOrder == null) return;

      final decodedOrder = jsonDecode(encodedOrder);
      if (decodedOrder is! List) {
        _showOrderStorageError('Draft pesanan tidak bisa dibaca.');
        return;
      }

      final restoredItems = <MenuProduct, int>{};
      for (final item in decodedOrder) {
        if (item is! Map<String, dynamic>) {
          _showOrderStorageError('Draft pesanan tidak bisa dibaca.');
          return;
        }

        final name = item['name'];
        final price = item['price'];
        final category = item['category'];
        final imageUrl = item['imageUrl'];
        final quantity = item['quantity'];
        if (name is! String ||
            name.isEmpty ||
            price is! int ||
            price <= 0 ||
            category is! String ||
            imageUrl is! String ||
            quantity is! int ||
            quantity <= 0) {
          _showOrderStorageError(
            'Draft pesanan tidak valid dan tidak bisa dipulihkan.',
          );
          return;
        }

        final matchingProducts = _menu.where(
          (product) =>
              product.name == name &&
              product.price == price &&
              product.category == category,
        );
        final product = matchingProducts.isNotEmpty
            ? matchingProducts.first
            : _buildRestoredProduct(
                name: name,
                price: price,
                category: category,
                imageUrl: imageUrl,
              );
        restoredItems[product] = (restoredItems[product] ?? 0) + quantity;
      }

      if (!mounted || restoredItems.isEmpty) return;
      setState(() {
        for (final entry in restoredItems.entries) {
          _cartItems[entry.key] = (_cartItems[entry.key] ?? 0) + entry.value;
        }
      });
    } on FormatException catch (error) {
      _showOrderStorageError(
        'Draft pesanan gagal dipulihkan: ${error.message}',
      );
    } on PlatformException catch (error) {
      _showOrderStorageError(
        'Penyimpanan pesanan gagal dibuka: ${error.message}',
      );
    } on MissingPluginException catch (error) {
      _showOrderStorageError(
        'Penyimpanan pesanan tidak tersedia: ${error.message}',
      );
    } finally {
      _hasRestoredOrder = true;
    }
  }

  Future<void> _persistOrder() async {
    if (!_hasRestoredOrder) await _restoreOrderTask;

    final encodedOrder = jsonEncode(
      _cartItems.entries
          .map(
            (entry) => {
              'name': entry.key.name,
              'price': entry.key.price,
              'category': entry.key.category,
              'imageUrl': entry.key.imageUrl,
              'quantity': entry.value,
            },
          )
          .toList(),
    );

    try {
      final preferences = await SharedPreferences.getInstance();
      final saved = await preferences.setString(_savedOrderKey, encodedOrder);
      if (!saved) {
        _showOrderStorageError('Pesanan gagal disimpan di perangkat.');
      }
    } on PlatformException catch (error) {
      _showOrderStorageError('Pesanan gagal disimpan: ${error.message}');
    } on MissingPluginException catch (error) {
      _showOrderStorageError(
        'Penyimpanan pesanan tidak tersedia: ${error.message}',
      );
    }
  }

  MenuProduct _buildRestoredProduct({
    required String name,
    required int price,
    required String category,
    required String imageUrl,
  }) {
    final isPastry = category == 'Pastry';
    final isNonCoffee = category == 'Non Kopi';
    return MenuProduct(
      name: name,
      price: price,
      category: category,
      imageUrl: imageUrl,
      icon: isPastry ? Icons.bakery_dining_rounded : Icons.local_cafe_rounded,
      color: isPastry
          ? const Color(0xFFB77C3C)
          : isNonCoffee
          ? const Color(0xFF68805A)
          : const Color(0xFF9B704E),
      background: isPastry
          ? const Color(0xFFF3E8D5)
          : isNonCoffee
          ? const Color(0xFFE6EBDD)
          : const Color(0xFFEDE3D5),
    );
  }

  void _showOrderStorageError(String message) {
    if (!mounted) {
      debugPrint(message);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    });
  }
}
