// ignore_for_file: file_names
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'manajemen.dart' show SalesStore, SalesTransaction;

enum HistoryDestination { menu, management, payment }

class HistoryNavigationResult {
  const HistoryNavigationResult(this.destination);

  final HistoryDestination destination;
}

class RiwayatPesananPage extends StatefulWidget {
  const RiwayatPesananPage({super.key});

  @override
  State<RiwayatPesananPage> createState() => _RiwayatPesananPageState();
}

class _RiwayatPesananPageState extends State<RiwayatPesananPage> {
  final _searchController = TextEditingController();
  final _workflowScrollController = ScrollController();
  final _pageScrollController = ScrollController();
  List<SalesTransaction> _transactions = [];
  bool _isLoading = true;
  String? _error;
  String? _deletingTransactionId;

  int get _totalIncome =>
      _transactions.fold(0, (total, transaction) => total + transaction.total);

  int get _totalItems => _transactions.fold(
    0,
    (total, transaction) => total + transaction.itemCount,
  );

  List<SalesTransaction> get _filteredTransactions {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return _transactions;

    return _transactions.where((transaction) {
      return transaction.id.toLowerCase().contains(query) ||
          transaction.paymentMethod.toLowerCase().contains(query) ||
          transaction.items.any(
            (item) => item.name.toLowerCase().contains(query),
          );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    _searchController.dispose();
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
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 10 : 16),
              child: Column(
                children: [
                  _buildHeader(isMobile),
                  SizedBox(height: isMobile ? 12 : 18),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadTransactions,
                      color: const Color(0xFF784326),
                      child: SingleChildScrollView(
                        controller: _pageScrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: EdgeInsets.all(isMobile ? 14 : 28),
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
      key: const ValueKey('history-logout'),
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
                message: '${_transactions.length} transaksi',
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
                        Icons.receipt_long_outlined,
                        color: Color(0xFF68472F),
                        size: 17,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${_transactions.length}',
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
          'PEMESANAN' => const ValueKey('history-back-button'),
          'MENU' => const ValueKey('history-workflow-menu'),
          'MANAJEMEN' => const ValueKey('history-workflow-management'),
          'PEMBAYARAN' => const ValueKey('history-workflow-payment'),
          'RIWAYAT PESANAN' => const ValueKey('history-page-workflow-step'),
          _ => null,
        },
        onTap: switch (label) {
          'PEMESANAN' => () => Navigator.of(
            context,
          ).pop<HistoryNavigationResult>(null),
          'MENU' => () => _navigateTo(HistoryDestination.menu),
          'MANAJEMEN' => () => _navigateTo(HistoryDestination.management),
          'PEMBAYARAN' => () => _navigateTo(HistoryDestination.payment),
          'RIWAYAT PESANAN' => _scrollToHistory,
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
          key: const ValueKey('history-workflow-navigation'),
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
                onPressed: _loadTransactions,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final transactions = _filteredTransactions;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Riwayat Pesanan',
          style: TextStyle(
            color: const Color(0xFFF7EEDC),
            fontSize: isMobile ? 22 : 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Daftar pesanan yang telah dibayar • ${_transactions.length} transaksi',
          style: const TextStyle(color: Color(0xFFE7D8C8), fontSize: 13),
        ),
        const SizedBox(height: 20),
        _buildSummaryCards(isMobile),
        const SizedBox(height: 22),
        TextField(
          key: const ValueKey('history-search-field'),
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari pesanan, produk, atau metode pembayaran',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: const Color(0xFFFFFAF0),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (transactions.isEmpty)
          _buildEmptyState(hasSearch: _searchController.text.isNotEmpty)
        else
          for (final transaction in transactions)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildTransactionCard(transaction),
            ),
      ],
    );
  }

  Widget _buildSummaryCards(bool isMobile) {
    final cards = [
      _HistorySummaryData(
        title: 'Total Pemasukan',
        value: _formatRupiah(_totalIncome),
        icon: Icons.payments_outlined,
        color: const Color(0xFF91C89E),
      ),
      _HistorySummaryData(
        title: 'Jumlah Pesanan',
        value: '${_transactions.length}',
        icon: Icons.receipt_long_outlined,
        color: const Color(0xFFF1BE83),
      ),
      _HistorySummaryData(
        title: 'Produk Terjual',
        value: '$_totalItems',
        icon: Icons.coffee_outlined,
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

  Widget _buildSummaryCard(_HistorySummaryData data, bool isMobile) {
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

  Widget _buildTransactionCard(SalesTransaction transaction) {
    final shortId = transaction.id.length > 6
        ? transaction.id.substring(transaction.id.length - 6)
        : transaction.id;
    return Container(
      key: ValueKey('history-transaction-${transaction.id}'),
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
            children: [
              Expanded(
                child: Text(
                  'Pesanan #$shortId',
                  style: const TextStyle(
                    color: Color(0xFF39291F),
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Text(
                _formatDateTime(transaction.createdAt.toLocal()),
                style: const TextStyle(
                  color: Color(0xFF877361),
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE9DCC6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                transaction.paymentMethod,
                style: const TextStyle(
                  color: Color(0xFF68472F),
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          for (final item in transaction.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.name}  ×  ${item.quantity}',
                      style: const TextStyle(
                        color: Color(0xFF554536),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Text(
                    _formatRupiah(item.subtotal),
                    style: const TextStyle(
                      color: Color(0xFF554536),
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          const Divider(color: Color(0xFFE9DDCC), height: 18),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(
                    color: Color(0xFF39291F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                _formatRupiah(transaction.total),
                style: const TextStyle(
                  color: Color(0xFF39291F),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                key: ValueKey('print-order-${transaction.id}'),
                onPressed: () => _printTransaction(transaction),
                icon: const Icon(Icons.print_outlined, size: 17),
                label: const Text('Cetak struk'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF68472F),
                  visualDensity: VisualDensity.compact,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                key: ValueKey('delete-order-${transaction.id}'),
                onPressed: _deletingTransactionId == transaction.id
                    ? null
                    : () => _confirmDeleteTransaction(transaction),
                icon: _deletingTransactionId == transaction.id
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline_rounded, size: 17),
                label: const Text('Hapus'),
                style: OutlinedButton.styleFrom(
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

  Future<void> _confirmDeleteTransaction(SalesTransaction transaction) async {
    final shortId = transaction.id.length > 6
        ? transaction.id.substring(transaction.id.length - 6)
        : transaction.id;
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('delete-order-dialog-${transaction.id}'),
        title: const Text('Hapus pesanan?'),
        content: Text('Pesanan #$shortId akan dihapus permanen dari riwayat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            key: ValueKey('confirm-delete-order-${transaction.id}'),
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

    setState(() => _deletingTransactionId = transaction.id);
    try {
      final updatedTransactions = _transactions
          .where((existing) => existing.id != transaction.id)
          .toList();
      final saved = await SalesStore.saveTransactions(updatedTransactions);
      if (!mounted) return;
      if (!saved) {
        throw PlatformException(
          code: 'save_failed',
          message: 'Data pesanan gagal disimpan.',
        );
      }

      setState(() => _transactions = updatedTransactions);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pesanan #$shortId berhasil dihapus.')),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pesanan gagal dihapus: ${error.message ?? error.code}',
          ),
        ),
      );
    } on MissingPluginException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Penyimpanan lokal tidak tersedia: ${error.message}'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingTransactionId = null);
      }
    }
  }

  Future<void> _printTransaction(SalesTransaction transaction) async {
    final pdf = pw.Document();
    final itemContentHeight = transaction.items.fold<double>(0, (height, item) {
      final nameLines = (item.name.length / 24).ceil().clamp(1, 4);
      return height + 12 + (nameLines - 1) * 4;
    });
    final receiptFormat = PdfPageFormat(
      80 * PdfPageFormat.mm,
      (70 + itemContentHeight).clamp(82, 280).toDouble() * PdfPageFormat.mm,
      marginAll: 5 * PdfPageFormat.mm,
    );
    pdf.addPage(
      pw.MultiPage(
        pageFormat: receiptFormat,
        build: (_) => [
          pw.Center(
            child: pw.Text(
              'KOPI-BOY',
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Center(
            child: pw.Text(
              'Pesona Kahuripan 13 Depan Taman Masjid',
              style: const pw.TextStyle(fontSize: 8),
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Center(
            child: pw.Text(
              'STRUK PEMBAYARAN',
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text('No. Pesanan: ${transaction.id}'),
          pw.Text(
            'Tanggal: ${_formatDateTime(transaction.createdAt.toLocal())}',
          ),
          pw.Text('Metode: ${transaction.paymentMethod}'),
          pw.Divider(),
          for (final item in transaction.items)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 6),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(item.name),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        '${item.quantity} x ${_formatRupiah(item.price)}',
                      ),
                      pw.Text(_formatRupiah(item.subtotal)),
                    ],
                  ),
                ],
              ),
            ),
          pw.Divider(),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'TOTAL',
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
              pw.Text(
                _formatRupiah(transaction.total),
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Center(child: pw.Text('Terima kasih')),
        ],
      ),
    );

    try {
      await Printing.layoutPdf(
        name: 'Struk-${transaction.id}',
        format: receiptFormat,
        onLayout: (_) => pdf.save(),
      );
    } on PlatformException catch (error) {
      if (mounted) {
        _showPrintMessage('Dialog cetak gagal dibuka: ${error.message}.');
      }
    } on MissingPluginException catch (error) {
      if (mounted) {
        _showPrintMessage('Fitur cetak tidak tersedia: ${error.message}.');
      }
    }
  }

  void _showPrintMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildEmptyState({required bool hasSearch}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
      decoration: BoxDecoration(
        color: const Color(0xFF291B14).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6E5746)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: Color(0xFFF1BE83),
            size: 42,
          ),
          const SizedBox(height: 12),
          Text(
            hasSearch ? 'Pesanan tidak ditemukan' : 'Belum ada riwayat pesanan',
            style: const TextStyle(
              color: Color(0xFFF7EEDC),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            hasSearch
                ? 'Coba kata kunci lain.'
                : 'Pesanan yang sudah dibayar akan tampil di sini.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFE7D8C8), fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final transactions = await SalesStore.loadTransactions();
      if (!mounted) return;
      transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      setState(() {
        _transactions = transactions;
        _isLoading = false;
      });
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Data riwayat tidak bisa dibaca: ${error.message}';
        _isLoading = false;
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'Riwayat gagal dimuat: ${error.message}';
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

  void _navigateTo(HistoryDestination destination) {
    Navigator.of(context).pop(HistoryNavigationResult(destination));
  }

  void _scrollToHistory() {
    if (!_pageScrollController.hasClients) return;
    _pageScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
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

  String _formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }
}

class _HistorySummaryData {
  const _HistorySummaryData({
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
