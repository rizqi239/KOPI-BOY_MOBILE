import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SalesLineItem {
  const SalesLineItem({
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String name;
  final int price;
  final int quantity;

  int get subtotal => price * quantity;

  Map<String, Object> toJson() => {
    'name': name,
    'price': price,
    'quantity': quantity,
  };

  factory SalesLineItem.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Detail transaksi tidak valid.');
    }

    final name = value['name'];
    final price = value['price'];
    final quantity = value['quantity'];
    if (name is! String ||
        name.isEmpty ||
        price is! int ||
        price <= 0 ||
        quantity is! int ||
        quantity <= 0) {
      throw const FormatException('Detail transaksi tidak valid.');
    }

    return SalesLineItem(name: name, price: price, quantity: quantity);
  }
}

class SalesTransaction {
  const SalesTransaction({
    required this.id,
    required this.createdAt,
    required this.items,
    this.paymentMethod = 'Tunai',
  });

  final String id;
  final DateTime createdAt;
  final List<SalesLineItem> items;
  final String paymentMethod;

  int get total => items.fold(0, (sum, item) => sum + item.subtotal);

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, Object> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'paymentMethod': paymentMethod,
    'items': items.map((item) => item.toJson()).toList(),
  };

  factory SalesTransaction.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Data transaksi tidak valid.');
    }

    final id = value['id'];
    final createdAtValue = value['createdAt'];
    final paymentMethodValue = value['paymentMethod'];
    final rawItems = value['items'];
    final createdAt = createdAtValue is String
        ? DateTime.tryParse(createdAtValue)
        : null;
    if (id is! String ||
        id.isEmpty ||
        createdAt == null ||
        rawItems is! List ||
        (paymentMethodValue != null &&
            (paymentMethodValue is! String || paymentMethodValue.isEmpty))) {
      throw const FormatException('Data transaksi tidak valid.');
    }

    return SalesTransaction(
      id: id,
      createdAt: createdAt,
      items: rawItems.map(SalesLineItem.fromJson).toList(),
      paymentMethod: paymentMethodValue is String
          ? paymentMethodValue
          : 'Tunai',
    );
  }
}

class SalesStore {
  SalesStore._();

  static const _storageKey = 'sales_transactions_v1';

  static Future<List<SalesTransaction>> loadTransactions() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedTransactions = preferences.getString(_storageKey);
    if (encodedTransactions == null) return [];

    final decoded = jsonDecode(encodedTransactions);
    if (decoded is! List) {
      throw const FormatException('Data transaksi tidak valid.');
    }

    return decoded.map(SalesTransaction.fromJson).toList();
  }

  static Future<bool> recordSale(
    List<SalesLineItem> items, {
    String paymentMethod = 'Tunai',
  }) async {
    if (items.isEmpty) {
      throw ArgumentError.value(items, 'items', 'Transaksi harus berisi item.');
    }

    final transactions = await loadTransactions();
    final now = DateTime.now();
    transactions.insert(
      0,
      SalesTransaction(
        id: now.microsecondsSinceEpoch.toString(),
        createdAt: now,
        items: List.unmodifiable(items),
        paymentMethod: paymentMethod,
      ),
    );
    return saveTransactions(transactions);
  }

  static Future<bool> saveTransactions(
    List<SalesTransaction> transactions,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(
      _storageKey,
      jsonEncode(
        transactions.map((transaction) => transaction.toJson()).toList(),
      ),
    );
  }
}

class ExpenseRecord {
  const ExpenseRecord({
    required this.id,
    required this.description,
    required this.category,
    required this.amount,
    required this.spentAt,
  });

  final String id;
  final String description;
  final String category;
  final int amount;
  final DateTime spentAt;

  Map<String, Object> toJson() => {
    'id': id,
    'description': description,
    'category': category,
    'amount': amount,
    'spentAt': spentAt.toIso8601String(),
  };

  factory ExpenseRecord.fromJson(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Data pengeluaran tidak valid.');
    }

    final id = value['id'];
    final description = value['description'];
    final category = value['category'];
    final amount = value['amount'];
    final spentAtValue = value['spentAt'];
    final spentAt = spentAtValue is String
        ? DateTime.tryParse(spentAtValue)
        : null;
    if (id is! String ||
        id.isEmpty ||
        description is! String ||
        description.trim().isEmpty ||
        category is! String ||
        category.trim().isEmpty ||
        amount is! int ||
        amount <= 0 ||
        spentAt == null) {
      throw const FormatException('Data pengeluaran tidak valid.');
    }

    return ExpenseRecord(
      id: id,
      description: description,
      category: category,
      amount: amount,
      spentAt: spentAt,
    );
  }
}

class ExpenseStore {
  ExpenseStore._();

  static const _storageKey = 'management_expenses_v1';

  static Future<List<ExpenseRecord>> loadExpenses() async {
    final preferences = await SharedPreferences.getInstance();
    final encodedExpenses = preferences.getString(_storageKey);
    if (encodedExpenses == null) return [];

    final decoded = jsonDecode(encodedExpenses);
    if (decoded is! List) {
      throw const FormatException('Data pengeluaran tidak valid.');
    }

    return decoded.map(ExpenseRecord.fromJson).toList();
  }

  static Future<bool> saveExpenses(List<ExpenseRecord> expenses) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(
      _storageKey,
      jsonEncode(expenses.map((expense) => expense.toJson()).toList()),
    );
  }
}

const _expenseCategories = ['Bahan Baku', 'Operasional', 'Gaji', 'Lainnya'];

enum ManagementDestination { menu, payment, history }

class ManagementNavigationResult {
  const ManagementNavigationResult(this.destination);

  final ManagementDestination destination;
}

class ManajemenPage extends StatefulWidget {
  const ManajemenPage({super.key});

  @override
  State<ManajemenPage> createState() => _ManajemenPageState();
}

class _ManajemenPageState extends State<ManajemenPage> {
  final _workflowScrollController = ScrollController();
  final _pageScrollController = ScrollController();
  List<ExpenseRecord> _expenses = [];
  List<SalesTransaction> _salesTransactions = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;

  DateTime get _now => DateTime.now();

  List<ExpenseRecord> get _todayExpenses => _expenses.where((expense) {
    final date = expense.spentAt.toLocal();
    final now = _now;
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }).toList();

  List<ExpenseRecord> get _monthExpenses => _expenses.where((expense) {
    final date = expense.spentAt.toLocal();
    final now = _now;
    return date.year == now.year && date.month == now.month;
  }).toList();

  int get _todayTotal =>
      _todayExpenses.fold(0, (sum, expense) => sum + expense.amount);

  int get _monthTotal =>
      _monthExpenses.fold(0, (sum, expense) => sum + expense.amount);

  List<SalesTransaction> get _todayTransactions =>
      _salesTransactions.where((transaction) {
        final date = transaction.createdAt.toLocal();
        final now = _now;
        return date.year == now.year &&
            date.month == now.month &&
            date.day == now.day;
      }).toList();

  List<SalesTransaction> get _monthTransactions =>
      _salesTransactions.where((transaction) {
        final date = transaction.createdAt.toLocal();
        final now = _now;
        return date.year == now.year && date.month == now.month;
      }).toList();

  int get _todayIncome =>
      _todayTransactions.fold(0, (sum, transaction) => sum + transaction.total);

  int get _monthIncome =>
      _monthTransactions.fold(0, (sum, transaction) => sum + transaction.total);

  @override
  void initState() {
    super.initState();
    _loadFinancialData();
  }

  @override
  void dispose() {
    _workflowScrollController.dispose();
    _pageScrollController.dispose();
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
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF382518).withValues(alpha: 0.96),
                    const Color(0xFF1E1712).withValues(alpha: 0.98),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(isMobile),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadFinancialData,
                    color: const Color(0xFF784326),
                    child: SingleChildScrollView(
                      controller: _pageScrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        isMobile ? 14 : 28,
                        isMobile ? 20 : 28,
                        isMobile ? 14 : 28,
                        32,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1200),
                          child: _buildContent(isMobile),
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
    final isCompact = MediaQuery.sizeOf(context).width < 1000;
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 12 : 28,
        isMobile ? 8 : 14,
        isMobile ? 12 : 28,
        isMobile ? 8 : 14,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF7EEDC),
        border: Border(bottom: BorderSide(color: Color(0xFFE9DDC7))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                key: const ValueKey('management-back-button'),
                tooltip: 'Kembali ke POS',
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Color(0xFF4A2919),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'KOPI-BOY',
                      style: TextStyle(
                        color: const Color(0xFF4A2919),
                        fontSize: isMobile ? 17 : 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const Text(
                      'MANAJEMEN KEUANGAN',
                      style: TextStyle(
                        color: Color(0xFF775C47),
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const ValueKey('refresh-finances-button'),
                tooltip: 'Perbarui data keuangan',
                onPressed: _loadFinancialData,
                icon: const Icon(
                  Icons.refresh_rounded,
                  color: Color(0xFF4A2919),
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 12 : 18),
          _buildWorkflowNav(isCompact: isCompact),
        ],
      ),
    );
  }

  Widget _buildWorkflowNav({required bool isCompact}) {
    const steps = [
      'PEMESANAN',
      'MENU',
      'MANAJEMEN',
      'PEMBAYARAN',
      'RIWAYAT PESANAN',
    ];

    Widget stepButton(String label) {
      return InkWell(
        key: switch (label) {
          'PEMESANAN' => const ValueKey('management-workflow-order'),
          'MENU' => const ValueKey('management-workflow-menu'),
          'MANAJEMEN' => const ValueKey('management-workflow-current'),
          'PEMBAYARAN' => const ValueKey('management-workflow-payment'),
          'RIWAYAT PESANAN' => const ValueKey('management-workflow-history'),
          _ => null,
        },
        onTap: switch (label) {
          'PEMESANAN' => () => Navigator.of(
            context,
          ).pop<ManagementNavigationResult>(null),
          'MENU' => () => _navigateTo(ManagementDestination.menu),
          'MANAJEMEN' => _scrollToManagement,
          'PEMBAYARAN' => () => _navigateTo(ManagementDestination.payment),
          'RIWAYAT PESANAN' => () => _navigateTo(ManagementDestination.history),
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
          key: const ValueKey('management-workflow-navigation'),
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

  void _navigateTo(ManagementDestination destination) {
    Navigator.of(context).pop(ManagementNavigationResult(destination));
  }

  void _scrollToManagement() {
    if (!_pageScrollController.hasClients) return;
    _pageScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Widget _buildContent(bool isMobile) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 100),
        child: Center(
          child: CircularProgressIndicator(color: Color(0xFFF1BE83)),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: Column(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Color(0xFFF1A69B),
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFF7EEDC)),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _loadFinancialData,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Ringkasan Keuangan',
          style: TextStyle(
            color: const Color(0xFFF7EEDC),
            fontSize: isMobile ? 22 : 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Pemasukan dan pengeluaran kedai • ${_formatDate(_now)}',
          style: const TextStyle(color: Color(0xFFE7D8C8), fontSize: 13),
        ),
        const SizedBox(height: 20),
        _buildSummaryCards(isMobile),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Riwayat Pengeluaran',
                style: TextStyle(
                  color: Color(0xFFF7EEDC),
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            Text(
              '${_expenses.length} catatan',
              style: const TextStyle(
                color: Color(0xFFE7D8C8),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton.icon(
            key: const ValueKey('create-expense-button'),
            onPressed: _isSaving ? null : _createExpense,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(isMobile ? 'Tambah pengeluaran' : 'Catat pengeluaran'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF784326),
              foregroundColor: const Color(0xFFFFFAF0),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_expenses.isEmpty)
          _buildEmptyState()
        else
          for (final expense in _expenses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildExpenseCard(expense),
            ),
      ],
    );
  }

  Widget _buildSummaryCards(bool isMobile) {
    final cards = [
      _SummaryCardData(
        title: 'Pemasukan Hari Ini',
        value: _formatRupiah(_todayIncome),
        icon: Icons.trending_up_rounded,
        color: const Color(0xFF91C89E),
      ),
      _SummaryCardData(
        title: 'Pemasukan Bulan Ini',
        value: _formatRupiah(_monthIncome),
        icon: Icons.account_balance_wallet_outlined,
        color: const Color(0xFF91C89E),
      ),
      _SummaryCardData(
        title: 'Pengeluaran Hari Ini',
        value: _formatRupiah(_todayTotal),
        icon: Icons.today_outlined,
        color: const Color(0xFFF1BE83),
      ),
      _SummaryCardData(
        title: 'Pengeluaran Bulan Ini',
        value: _formatRupiah(_monthTotal),
        icon: Icons.payments_outlined,
        color: const Color(0xFFF1A69B),
      ),
      _SummaryCardData(
        title: 'Jumlah Catatan',
        value: '${_expenses.length}',
        icon: Icons.receipt_long_outlined,
        color: const Color(0xFFB5C9E8),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : (constraints.maxWidth >= 560 ? 2 : 1);
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final card in cards)
              SizedBox(
                width: cardWidth,
                child: _buildSummaryCard(card, isMobile),
              ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryCard(_SummaryCardData data, bool isMobile) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF7EEDC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(data.icon, color: data.color, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  style: const TextStyle(
                    color: Color(0xFF775C47),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  data.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: const Color(0xFF39291F),
                    fontSize: isMobile ? 19 : 21,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(ExpenseRecord expense) {
    return Container(
      key: ValueKey('expense-card-${expense.id}'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.description,
                      style: const TextStyle(
                        color: Color(0xFF39291F),
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      expense.category,
                      style: const TextStyle(
                        color: Color(0xFF877361),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatRupiah(expense.amount),
                style: const TextStyle(
                  color: Color(0xFFAA3730),
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  _formatDate(expense.spentAt.toLocal()),
                  style: const TextStyle(
                    color: Color(0xFF877361),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                key: ValueKey('edit-expense-${expense.id}'),
                onPressed: _isSaving ? null : () => _editExpense(expense),
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('Edit'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF784326),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                key: ValueKey('delete-expense-${expense.id}'),
                onPressed: _isSaving
                    ? null
                    : () => _confirmDeleteExpense(expense),
                icon: const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('Hapus'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFFAA3730),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: const Color(0xFF291B14).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6E5746)),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            color: Color(0xFFF1BE83),
            size: 42,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada pengeluaran',
            style: TextStyle(
              color: Color(0xFFF7EEDC),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Catat biaya bahan baku atau operasional kedai di sini.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFFE7D8C8), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _createExpense() async {
    final draft = await showDialog<_ExpenseDraft>(
      context: context,
      builder: (_) => const _ExpenseEditorDialog(),
    );
    if (!mounted || draft == null) return;

    final now = DateTime.now();
    final expense = ExpenseRecord(
      id: now.microsecondsSinceEpoch.toString(),
      description: draft.description,
      category: draft.category,
      amount: draft.amount,
      spentAt: draft.spentAt,
    );
    await _saveExpenses([expense, ..._expenses]);
  }

  Future<void> _editExpense(ExpenseRecord expense) async {
    final draft = await showDialog<_ExpenseDraft>(
      context: context,
      builder: (_) => _ExpenseEditorDialog(expense: expense),
    );
    if (!mounted || draft == null) return;

    final updatedExpenses = _expenses
        .map(
          (existing) => existing.id == expense.id
              ? ExpenseRecord(
                  id: existing.id,
                  description: draft.description,
                  category: draft.category,
                  amount: draft.amount,
                  spentAt: draft.spentAt,
                )
              : existing,
        )
        .toList();
    await _saveExpenses(updatedExpenses);
  }

  Future<void> _confirmDeleteExpense(ExpenseRecord expense) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('delete-expense-dialog-${expense.id}'),
        title: const Text('Hapus pengeluaran?'),
        content: const Text(
          'Catatan pengeluaran ini akan dihapus dari ringkasan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: ValueKey('confirm-delete-expense-${expense.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFAA3730),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || shouldDelete != true) return;

    final updatedExpenses = _expenses
        .where((existing) => existing.id != expense.id)
        .toList();
    await _saveExpenses(updatedExpenses);
  }

  Future<void> _saveExpenses(List<ExpenseRecord> updatedExpenses) async {
    setState(() => _isSaving = true);
    try {
      final saved = await ExpenseStore.saveExpenses(updatedExpenses);
      if (!mounted) return;
      if (!saved) {
        _showMessage('Pengeluaran gagal disimpan.');
        return;
      }

      setState(() {
        _expenses = updatedExpenses
          ..sort((a, b) => b.spentAt.compareTo(a.spentAt));
      });
      _showMessage('Pengeluaran berhasil disimpan.');
    } on PlatformException catch (error) {
      _showMessage('Penyimpanan pengeluaran gagal: ${error.message}.');
    } on MissingPluginException catch (error) {
      _showMessage('Penyimpanan lokal tidak tersedia: ${error.message}.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _loadFinancialData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final expenses = await ExpenseStore.loadExpenses();
      final transactions = await SalesStore.loadTransactions();
      if (!mounted) return;
      expenses.sort((a, b) => b.spentAt.compareTo(a.spentAt));
      setState(() {
        _expenses = expenses;
        _salesTransactions = transactions;
        _isLoading = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Data keuangan tidak bisa dibaca: ${error.message}';
        _isLoading = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Data keuangan gagal dimuat: ${error.message}';
        _isLoading = false;
      });
    } on MissingPluginException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Penyimpanan lokal tidak tersedia: ${error.message}';
        _isLoading = false;
      });
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatRupiah(int amount) {
    final digits = amount.toString();
    final formatted = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => '.',
    );
    return 'Rp$formatted';
  }

  String _formatDate(DateTime date) {
    return '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year}';
  }

  String _twoDigits(int value) => value.toString().padLeft(2, '0');
}

class _SummaryCardData {
  const _SummaryCardData({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
}

class _ExpenseDraft {
  const _ExpenseDraft({
    required this.description,
    required this.category,
    required this.amount,
    required this.spentAt,
  });

  final String description;
  final String category;
  final int amount;
  final DateTime spentAt;
}

class _ExpenseEditorDialog extends StatefulWidget {
  const _ExpenseEditorDialog({this.expense});

  final ExpenseRecord? expense;

  @override
  State<_ExpenseEditorDialog> createState() => _ExpenseEditorDialogState();
}

class _ExpenseEditorDialogState extends State<_ExpenseEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late String _category;
  late DateTime _spentAt;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    _descriptionController = TextEditingController(
      text: expense?.description ?? '',
    );
    _amountController = TextEditingController(
      text: expense?.amount.toString() ?? '',
    );
    _category = expense?.category ?? _expenseCategories.first;
    _spentAt = expense?.spentAt ?? DateTime.now();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.expense != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit pengeluaran' : 'Catat pengeluaran'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const ValueKey('expense-description-field'),
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    hintText: 'Contoh: Belanja biji kopi',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? 'Keterangan wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: const ValueKey('expense-category-field'),
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final category in _expenseCategories)
                      DropdownMenuItem(value: category, child: Text(category)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _category = value);
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('expense-amount-field'),
                  controller: _amountController,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah pengeluaran (Rp)',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (value) {
                    final amount = int.tryParse(value ?? '');
                    return amount == null || amount <= 0
                        ? 'Masukkan jumlah yang valid'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    key: const ValueKey('choose-expense-date-button'),
                    onPressed: _chooseDate,
                    icon: const Icon(Icons.calendar_today_outlined, size: 17),
                    label: Text('Tanggal: ${_formatDate(_spentAt)}'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const ValueKey('save-expense-button'),
          onPressed: _save,
          child: Text(isEditing ? 'Simpan perubahan' : 'Simpan pengeluaran'),
        ),
      ],
    );
  }

  Future<void> _chooseDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _spentAt,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (selectedDate == null || !mounted) return;
    setState(() {
      _spentAt = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        _spentAt.hour,
        _spentAt.minute,
      );
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop(
      _ExpenseDraft(
        description: _descriptionController.text.trim(),
        category: _category,
        amount: int.parse(_amountController.text),
        spentAt: _spentAt,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
