import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PembayaranItem {
  const PembayaranItem({
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String name;
  final int price;
  final int quantity;

  int get subtotal => price * quantity;
}

enum PaymentDestination { menu, management, history }

sealed class PaymentResult {
  const PaymentResult();
}

final class PaymentCompletedResult extends PaymentResult {
  const PaymentCompletedResult({required this.method});

  final String method;
}

final class PaymentNavigationResult extends PaymentResult {
  const PaymentNavigationResult(this.destination);

  final PaymentDestination destination;
}

const _paymentMethods = ['QRIS', 'DANA', 'Bank BCA', 'Bank BSI', 'Tunai'];
const _merchantName = 'KOPI-BOY';
const _danaNumber = '085888475437';
const _bcaAccountNumber = '7236157231';
const _bsiAccountNumber = '72352871001';
const _accountHolderName = 'RIZQI RAMADHAN';

class PembayaranPage extends StatefulWidget {
  const PembayaranPage({super.key, required this.items, this.isAdmin = false});

  final List<PembayaranItem> items;
  final bool isAdmin;

  @override
  State<PembayaranPage> createState() => _PembayaranPageState();
}

class _PembayaranPageState extends State<PembayaranPage> {
  final _cashController = TextEditingController();
  final _workflowScrollController = ScrollController();
  final _pageScrollController = ScrollController();
  String _selectedMethod = 'Tunai';
  bool _nonCashPaymentVerified = false;

  int get _total =>
      widget.items.fold(0, (total, item) => total + item.subtotal);

  int get _cashReceived => int.tryParse(_cashController.text) ?? 0;

  int get _change => _cashReceived > _total ? _cashReceived - _total : 0;

  bool get _isCashSelected => _selectedMethod == 'Tunai';

  bool get _canCompletePayment =>
      widget.items.isNotEmpty &&
      (_isCashSelected ? _cashReceived >= _total : _nonCashPaymentVerified);

  List<int> get _quickAmounts {
    if (_total <= 0) return const [];
    final nextFiftyThousand = ((_total + 49999) ~/ 50000) * 50000;
    return {_total, nextFiftyThousand, nextFiftyThousand + 50000}.toList()
      ..sort();
  }

  @override
  void dispose() {
    _cashController.dispose();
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
                  child: SingleChildScrollView(
                    key: const ValueKey('payment-page-scroll-view'),
                    controller: _pageScrollController,
                    padding: EdgeInsets.fromLTRB(
                      isMobile ? 14 : 28,
                      isMobile ? 20 : 28,
                      isMobile ? 14 : 28,
                      32,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: _buildPaymentContent(isMobile),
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
      key: const ValueKey('payment-logout'),
      onPressed: () => Navigator.of(context).maybePop(false),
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
                message: 'Jumlah item pembayaran',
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
                        '${widget.items.fold<int>(0, (total, item) => total + item.quantity)}',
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
    final steps = widget.isAdmin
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
        key: label == 'PEMBAYARAN'
            ? const ValueKey('payment-page-workflow-step')
            : label == 'PEMESANAN'
            ? const ValueKey('payment-back-button')
            : ValueKey('payment-workflow-${label.toLowerCase().replaceAll(' ', '-')}'),
        onTap: switch (label) {
          'PEMESANAN' => () => Navigator.of(context).pop<PaymentResult>(null),
          'MENU' => () => _navigateTo(PaymentDestination.menu),
          'MANAJEMEN' => () => _navigateTo(PaymentDestination.management),
          'PEMBAYARAN' => _scrollToPayment,
          'RIWAYAT PESANAN' => () => _navigateTo(PaymentDestination.history),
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
          key: const ValueKey('payment-workflow-navigation'),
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

  Widget _buildPaymentContent(bool isMobile) {
    if (widget.items.isEmpty) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 36),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAF0),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              color: Color(0xFF784326),
              size: 44,
            ),
            SizedBox(height: 12),
            Text(
              'Belum ada order untuk dibayar',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF39291F),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Tambahkan produk ke order terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF775C47), fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Selesaikan Pembayaran',
          style: TextStyle(
            color: const Color(0xFFF7EEDC),
            fontSize: isMobile ? 22 : 28,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Periksa pesanan dan masukkan jumlah uang yang diterima.',
          style: TextStyle(color: Color(0xFFE7D8C8), fontSize: 13),
        ),
        const SizedBox(height: 20),
        _buildOrderCard(),
        const SizedBox(height: 16),
        _buildPaymentMethodCard(isMobile),
        const SizedBox(height: 16),
        if (_isCashSelected) ...[
          _buildCashCard(isMobile),
          const SizedBox(height: 16),
          _buildChangeCard(),
        ] else ...[
          _buildSelectedPaymentDetails(),
          const SizedBox(height: 12),
          _buildNonCashConfirmation(),
        ],
        const SizedBox(height: 18),
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            key: const ValueKey('complete-payment-button'),
            onPressed: _canCompletePayment ? _completePayment : null,
            icon: const Icon(Icons.check_circle_outline_rounded),
            label: const Text(
              'KONFIRMASI PEMBAYARAN',
              style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.5),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF128A66),
              disabledBackgroundColor: const Color(0xFF7F8F83),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodCard(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Metode Pembayaran',
            style: TextStyle(
              color: Color(0xFF39291F),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final method in _paymentMethods)
                ChoiceChip(
                  key: ValueKey('payment-method-$method'),
                  selected: _selectedMethod == method,
                  onSelected: (_) {
                    setState(() {
                      _selectedMethod = method;
                      _nonCashPaymentVerified = false;
                    });
                  },
                  avatar: Icon(
                    _paymentMethodIcon(method),
                    size: isMobile ? 16 : 18,
                    color: _selectedMethod == method
                        ? const Color(0xFFFFFAF0)
                        : const Color(0xFF784326),
                  ),
                  label: Text(method),
                  selectedColor: const Color(0xFF784326),
                  labelStyle: TextStyle(
                    color: _selectedMethod == method
                        ? const Color(0xFFFFFAF0)
                        : const Color(0xFF39291F),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNonCashConfirmation() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Column(
        children: [
          Text(
            'Selesaikan pembayaran melalui $_selectedMethod, lalu verifikasi '
            'uang telah diterima sebelum mengonfirmasi.',
            style: const TextStyle(
              color: Color(0xFF554536),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Checkbox(
                key: const ValueKey('verify-noncash-payment'),
                value: _nonCashPaymentVerified,
                onChanged: (value) =>
                    setState(() => _nonCashPaymentVerified = value ?? false),
                activeColor: const Color(0xFF128A66),
              ),
              const Expanded(
                child: Text(
                  'Pembayaran sudah diterima',
                  style: TextStyle(
                    color: Color(0xFF39291F),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedPaymentDetails() {
    return switch (_selectedMethod) {
      'QRIS' => Container(
        key: const ValueKey('qris-payment-card'),
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAF0),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE9DDCC)),
        ),
        child: Column(
          children: [
            Image.asset(
              'assets/qris_kopi_boy.jpeg',
              key: const ValueKey('qris-payment-image'),
              height: 360,
              fit: BoxFit.contain,
              semanticLabel: 'QRIS pembayaran $_merchantName',
            ),
            const SizedBox(height: 8),
            const Text(
              'Scan QRIS untuk membayar',
              style: TextStyle(
                color: Color(0xFF39291F),
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Pastikan nama merchant pada QR sesuai sebelum melanjutkan.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF775C47),
                fontSize: 12,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
      'DANA' => _buildAccountCard(
        title: 'Nomor DANA',
        accountNumber: _danaNumber,
      ),
      'Bank BCA' => _buildAccountCard(
        title: 'Rekening Bank BCA',
        accountNumber: _bcaAccountNumber,
        accountHolder: _accountHolderName,
      ),
      'Bank BSI' => _buildAccountCard(
        title: 'Rekening Bank BSI',
        accountNumber: _bsiAccountNumber,
        accountHolder: _accountHolderName,
      ),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildAccountCard({
    required String title,
    required String accountNumber,
    String? accountHolder,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF775C47),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  accountNumber,
                  key: ValueKey('payment-account-$accountNumber'),
                  style: const TextStyle(
                    color: Color(0xFF39291F),
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              IconButton(
                key: ValueKey('copy-payment-account-$accountNumber'),
                tooltip: 'Salin nomor',
                onPressed: () => _copyAccountNumber(accountNumber),
                icon: const Icon(Icons.copy_rounded, color: Color(0xFF784326)),
              ),
            ],
          ),
          if (accountHolder != null) ...[
            const SizedBox(height: 4),
            Text(
              'Atas nama $accountHolder',
              style: const TextStyle(
                color: Color(0xFF554536),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _copyAccountNumber(String accountNumber) async {
    try {
      await Clipboard.setData(ClipboardData(text: accountNumber));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor pembayaran disalin.')),
      );
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nomor gagal disalin: ${error.message}.')),
      );
    }
  }

  Widget _buildOrderCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Rincian Order',
            style: TextStyle(
              color: Color(0xFF39291F),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          for (final item in widget.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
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
          const Divider(color: Color(0xFFE9DDCC), height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total Pembayaran',
                  style: TextStyle(
                    color: Color(0xFF39291F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                _formatRupiah(_total),
                key: const ValueKey('payment-total'),
                style: const TextStyle(
                  color: Color(0xFF39291F),
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCashCard(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFAF0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9DDCC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Pembayaran Tunai',
            style: TextStyle(
              color: Color(0xFF39291F),
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('cash-received-field'),
            controller: _cashController,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'Uang diterima',
              prefixText: 'Rp ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in _quickAmounts)
                OutlinedButton(
                  key: ValueKey('cash-quick-amount-$amount'),
                  onPressed: () => _setCashAmount(amount),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF784326),
                    visualDensity: isMobile
                        ? VisualDensity.compact
                        : VisualDensity.standard,
                  ),
                  child: Text(_formatRupiah(amount)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChangeCard() {
    final enoughCash = _cashReceived >= _total;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF291B14).withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF6E5746)),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Kembalian',
              style: TextStyle(
                color: Color(0xFFF7EEDC),
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            enoughCash ? _formatRupiah(_change) : 'Uang kurang',
            key: const ValueKey('payment-change'),
            style: TextStyle(
              color: enoughCash
                  ? const Color(0xFF91C89E)
                  : const Color(0xFFF1A69B),
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  void _setCashAmount(int amount) {
    setState(() {
      _cashController.text = amount.toString();
      _cashController.selection = TextSelection.collapsed(
        offset: _cashController.text.length,
      );
    });
  }

  void _completePayment() {
    if (!_canCompletePayment) return;
    Navigator.of(context).pop(
      PaymentCompletedResult(method: _selectedMethod),
    );
  }

  void _navigateTo(PaymentDestination destination) {
    Navigator.of(context).pop(PaymentNavigationResult(destination));
  }

  void _scrollToPayment() {
    if (!_pageScrollController.hasClients) return;
    _pageScrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  IconData _paymentMethodIcon(String method) {
    return switch (method) {
      'QRIS' => Icons.qr_code_2_rounded,
      'DANA' => Icons.account_balance_wallet_outlined,
      'Bank BCA' || 'Bank BSI' => Icons.account_balance_outlined,
      _ => Icons.payments_outlined,
    };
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
