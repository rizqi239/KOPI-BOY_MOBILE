import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:file_baru/Login.dart';
import 'package:file_baru/Register.dart';
import 'package:file_baru/auth_service.dart';
import 'package:file_baru/dashboard.dart';
import 'package:file_baru/manajemen.dart'
    show ExpenseStore, ManajemenPage, SalesLineItem, SalesStore;
import 'package:file_baru/menu.dart' show MenuProduct, menuProducts;
import 'package:file_baru/riwayat%20pesanan.dart' show RiwayatPesananPage;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Role ditentukan dari allowlist email manual', () {
    expect(roleForEmail(' Rizqi@gmail.com '), UserRole.admin);
    expect(roleForEmail('customer@example.com'), UserRole.customer);
  });

  testWidgets('Tautan Daftar di sini membuka halaman register', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());

    final registerLink = find.byKey(const ValueKey('register-link'));
    await tester.ensureVisible(registerLink);
    await tester.tap(registerLink);
    await tester.pumpAndSettle();

    expect(find.text('Buat akun baru'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke akun'), findsOneWidget);
  });

  testWidgets('Header login tampil di layar mobile', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Header register menampilkan tombol Login dan Daftar di mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: RegisterPage()));

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Daftar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Daftar'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard POS menampilkan menu dan filter kategori bekerja', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );

    expect(find.text('Ringkasan Order'), findsOneWidget);
    expect(find.text('Matcha Latte'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Non Kopi'));
    await tester.pump();

    expect(find.text('Matcha Latte'), findsOneWidget);
    expect(find.text('Butter Scout'), findsNothing);
    expect(tester.takeException(), isNull);

    final menuCard = find.byKey(const ValueKey('product-card-Matcha Latte'));
    await tester.ensureVisible(menuCard);
    await tester.tap(menuCard);
    await tester.pumpAndSettle();

    expect(find.text('1 x Rp28.000'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.add_rounded));
    await tester.pump();

    expect(find.text('1 x Rp28.000'), findsOneWidget);

    final addButton = find.widgetWithText(FilledButton, 'Tambahkan');
    await tester.ensureVisible(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(find.text('3 x Rp28.000'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final resetButton = find.byKey(const ValueKey('reset-order-button'));
    await tester.ensureVisible(resetButton);
    await tester.tap(resetButton);
    await tester.pumpAndSettle();

    expect(find.text('BELUM ADA PESANAN'), findsOneWidget);
    expect(find.text('3 x Rp28.000'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pelanggan hanya melihat menu, pemesanan, dan pembayaran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.customer)),
    );

    expect(
      find.byKey(const ValueKey('workflow-step-management')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('workflow-step-history')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('workflow-step-menu')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('create-menu-button')), findsNothing);
    expect(find.byKey(const ValueKey('edit-menu-Matcha Latte')), findsNothing);
    expect(
      find.byKey(const ValueKey('delete-menu-Matcha Latte')),
      findsNothing,
    );
    expect(find.text('MANAJEMEN'), findsNothing);
    expect(find.text('RIWAYAT PESANAN'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('menu-page-view-order')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('workflow-step-payment')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('payment-workflow-management')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('payment-workflow-riwayat-pesanan')),
      findsNothing,
    );
    expect(find.text('PEMBAYARAN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login meneruskan role admin dari sesi autentikasi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _FakeAuthService(role: UserRole.admin);
    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: authService)),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Rizqi@gmail.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.byKey(const ValueKey('login-role-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk sekarang'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('workflow-step-management')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('workflow-step-history')), findsOneWidget);

    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();

    expect(authService.signOutCalled, isTrue);
    expect(find.text('Masuk ke akun'), findsOneWidget);
    expect(find.text('Ringkasan Order'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login menolak role pilihan yang tidak sesuai akun', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: LoginPage(authService: authService)),
    );

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password123');
    await tester.tap(find.byKey(const ValueKey('login-role-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Masuk sekarang'));
    await tester.pumpAndSettle();

    expect(authService.signOutCalled, isTrue);
    expect(
      find.text('Role yang dipilih tidak sesuai dengan role akun.'),
      findsOneWidget,
    );
    expect(find.text('Ringkasan Order'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard mobile sempit tidak overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );

    expect(find.text('Matcha Latte'), findsOneWidget);
    expect(find.text('Ringkasan Order'), findsOneWidget);
    expect(find.text('PEMESANAN'), findsOneWidget);
    expect(find.text('MENU'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('workflow-navigation')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('RIWAYAT PESANAN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Header pembayaran mengikuti POS dan responsif di mobile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.drag(
      find.byKey(const ValueKey('workflow-navigation')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    final paymentStep = find.byKey(const ValueKey('workflow-step-payment'));
    await tester.tap(paymentStep);
    await tester.pumpAndSettle();

    expect(find.text('KOPI-BOY'), findsOneWidget);
    expect(find.text('KOPI-BOY  —  POINT OF SALE'), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-logout')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('payment-workflow-navigation')),
      findsOneWidget,
    );
    await tester.drag(
      find.byKey(const ValueKey('payment-workflow-navigation')),
      const Offset(-500, 0),
    );
    await tester.pumpAndSettle();
    final historyStep = find.byKey(
      const ValueKey('payment-workflow-riwayat-pesanan'),
    );
    await tester.tap(historyStep);
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tombol MENU membuka halaman dan menambah produk ke order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );

    await tester.tap(find.byKey(const ValueKey('workflow-step-menu')));
    await tester.pumpAndSettle();

    final menuHeader = find.byKey(
      const ValueKey('menu-page-workflow-navigation'),
    );
    expect(
      find.descendant(of: menuHeader, matching: find.text('PEMESANAN')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('menu-page-logout')), findsOneWidget);
    expect(find.text('Daftar Menu'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('menu-page-product-Matcha Latte')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-page-view-order')));
    await tester.pumpAndSettle();

    final orderTitle = find.text('Ringkasan Order');
    final orderTop = tester.getTopLeft(orderTitle).dy;
    expect(orderTop, greaterThanOrEqualTo(0));
    expect(orderTop, lessThan(tester.view.physicalSize.height));
    expect(find.text('1 x Rp28.000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Header halaman menu membuka halaman lain', (tester) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();

    Future<void> openMenu() async {
      await tester.tap(find.byKey(const ValueKey('workflow-step-menu')));
      await tester.pumpAndSettle();
    }

    await openMenu();
    await tester.tap(find.byKey(const ValueKey('menu-page-step-manajemen')));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Keuangan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('management-back-button')));
    await tester.pumpAndSettle();

    await openMenu();
    await tester.tap(
      find.byKey(const ValueKey('menu-page-step-riwayat-pesanan')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('history-back-button')));
    await tester.pumpAndSettle();

    await openMenu();
    await tester.tap(find.byKey(const ValueKey('menu-page-step-pembayaran')));
    await tester.pumpAndSettle();
    expect(find.text('Pembayaran Tunai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Header manajemen membuka menu, riwayat, dan pembayaran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();

    Future<void> openManagement() async {
      await tester.tap(find.byKey(const ValueKey('workflow-step-management')));
      await tester.pumpAndSettle();
    }

    await openManagement();
    await tester.tap(find.byKey(const ValueKey('management-workflow-menu')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('menu-page-workflow-navigation')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('menu-page-back')));
    await tester.pumpAndSettle();

    await openManagement();
    await tester.tap(find.byKey(const ValueKey('management-workflow-history')));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('history-back-button')));
    await tester.pumpAndSettle();

    await openManagement();
    await tester.tap(find.byKey(const ValueKey('management-workflow-payment')));
    await tester.pumpAndSettle();
    expect(find.text('Pembayaran Tunai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Draft order dipulihkan setelah Dashboard dibuat ulang', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 x Rp28.000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Checkout mencatat penjualan dan Manajemen fokus pengeluaran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('process-order-button')));
    await tester.pumpAndSettle();

    expect(find.text('Pembayaran Tunai'), findsOneWidget);
    expect(await SalesStore.loadTransactions(), isEmpty);
    await tester.enterText(
      find.byKey(const ValueKey('cash-received-field')),
      '28000',
    );
    await tester.pump();
    final completePaymentButton = find.byKey(
      const ValueKey('complete-payment-button'),
    );
    await tester.ensureVisible(completePaymentButton);
    await tester.tap(completePaymentButton);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Terima kasih, pesanan Anda sudah kami terima. Silakan menunggu.',
      ),
      findsOneWidget,
    );
    final transactions = await SalesStore.loadTransactions();
    expect(transactions, hasLength(1));
    expect(transactions.single.total, 28000);
    expect(find.text('BELUM ADA PESANAN'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('workflow-step-management')));
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan Keuangan'), findsOneWidget);
    expect(find.text('Belum ada pengeluaran'), findsOneWidget);
    expect(find.text('Pemasukan Hari Ini'), findsOneWidget);
    expect(find.text('Pemasukan Bulan Ini'), findsOneWidget);
    expect(find.text('Rp28.000'), findsAtLeastNWidgets(2));
    expect(find.text('Matcha Latte'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pembayaran tunai menghitung kembalian dan mencatat penjualan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();

    final paymentStep = find.byKey(const ValueKey('workflow-step-payment'));
    await tester.ensureVisible(paymentStep);
    await tester.tap(paymentStep);
    await tester.pumpAndSettle();

    expect(find.text('Pembayaran Tunai'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('payment-total'))).data,
      'Rp28.000',
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('complete-payment-button')),
          )
          .onPressed,
      isNull,
    );

    await tester.enterText(
      find.byKey(const ValueKey('cash-received-field')),
      '50000',
    );
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('payment-change'))).data,
      'Rp22.000',
    );

    final completePaymentButton = find.byKey(
      const ValueKey('complete-payment-button'),
    );
    await tester.ensureVisible(completePaymentButton);
    await tester.tap(completePaymentButton);
    await tester.pumpAndSettle();

    final transactions = await SalesStore.loadTransactions();
    expect(transactions, hasLength(1));
    expect(transactions.single.total, 28000);
    expect(find.text('BELUM ADA PESANAN'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Riwayat pesanan menampilkan penjualan dan metode pembayaran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await SalesStore.recordSale(const [
      SalesLineItem(name: 'Americano', price: 28000, quantity: 2),
    ], paymentMethod: 'Bank BCA');
    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );

    final historyStep = find.byKey(const ValueKey('workflow-step-history'));
    await tester.ensureVisible(historyStep);
    await tester.tap(historyStep);
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Pesanan'), findsOneWidget);
    expect(find.text('Bank BCA'), findsOneWidget);
    expect(find.text('Americano  ×  2'), findsOneWidget);
    expect(find.text('Rp56.000'), findsAtLeastNWidgets(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Header riwayat dapat membuka menu, manajemen, dan pembayaran', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();

    Future<void> openHistory() async {
      final historyStep = find.byKey(const ValueKey('workflow-step-history'));
      await tester.ensureVisible(historyStep);
      await tester.tap(historyStep);
      await tester.pumpAndSettle();
    }

    await openHistory();
    await tester.tap(find.byKey(const ValueKey('history-workflow-menu')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('menu-page-workflow-navigation')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('menu-page-back')));
    await tester.pumpAndSettle();

    await openHistory();
    await tester.tap(find.byKey(const ValueKey('history-workflow-management')));
    await tester.pumpAndSettle();
    expect(find.text('Ringkasan Keuangan'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('management-back-button')));
    await tester.pumpAndSettle();

    await openHistory();
    await tester.tap(find.byKey(const ValueKey('history-workflow-payment')));
    await tester.pumpAndSettle();
    expect(find.text('Pembayaran Tunai'), findsOneWidget);
  });

  testWidgets('Riwayat alternatif menyediakan tombol cetak struk', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await SalesStore.recordSale(const [
      SalesLineItem(name: 'Americano', price: 28000, quantity: 1),
    ], paymentMethod: 'Tunai');
    final transaction = (await SalesStore.loadTransactions()).single;
    await tester.pumpWidget(const MaterialApp(home: RiwayatPesananPage()));
    await tester.pumpAndSettle();

    expect(
      find.byKey(ValueKey('print-order-${transaction.id}')),
      findsOneWidget,
    );
  });

  testWidgets('Riwayat pesanan bisa dilihat, diedit, dan dihapus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await SalesStore.recordSale(const [
      SalesLineItem(name: 'Americano', price: 28000, quantity: 2),
    ], paymentMethod: 'Bank BCA');
    final transaction = (await SalesStore.loadTransactions()).single;
    await tester.pumpWidget(const MaterialApp(home: RiwayatPesananPage()));
    await tester.pumpAndSettle();

    final printButton = find.byKey(ValueKey('print-order-${transaction.id}'));
    await tester.ensureVisible(printButton);
    await tester.tap(printButton);
    await tester.pumpAndSettle();
    expect(find.text('Pratinjau Struk'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('print-receipt-now-button')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('receipt-preview-back-button')));
    await tester.pumpAndSettle();

    final viewButton = find.byKey(ValueKey('view-order-${transaction.id}'));
    await tester.ensureVisible(viewButton);
    await tester.tap(viewButton);
    await tester.pumpAndSettle();
    expect(find.text('Detail Pesanan'), findsOneWidget);
    expect(find.textContaining('Americano'), findsWidgets);
    expect(
      find.byKey(ValueKey('print-order-receipt-${transaction.id}')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(ValueKey('print-order-receipt-${transaction.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pratinjau Struk'), findsOneWidget);
    expect(find.text('KOPI-BOY'), findsOneWidget);
    expect(find.text('Pesona Kahuripan 13 Depan Taman Masjid'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('print-receipt-now-button')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('receipt-preview-back-button')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('close-order-detail-${transaction.id}')),
    );
    await tester.pumpAndSettle();

    final editButton = find.byKey(ValueKey('edit-order-${transaction.id}'));
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('edit-order-name-field-0')),
      'Cold Brew',
    );
    await tester.enterText(
      find.byKey(const ValueKey('edit-order-price-field-0')),
      '30000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('edit-order-quantity-field-0')),
      '3',
    );
    await tester.tap(find.byKey(const ValueKey('save-order-edit-button')));
    await tester.pumpAndSettle();

    var transactions = await SalesStore.loadTransactions();
    expect(transactions.single.items.single.name, 'Cold Brew');
    expect(transactions.single.total, 90000);
    expect(find.text('Rp90.000'), findsAtLeastNWidgets(1));

    final deleteButton = find.byKey(ValueKey('delete-order-${transaction.id}'));
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('confirm-delete-order-${transaction.id}')),
    );
    await tester.pumpAndSettle();

    transactions = await SalesStore.loadTransactions();
    expect(transactions, isEmpty);
    expect(find.text('Belum ada riwayat pesanan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Metode non-tunai perlu verifikasi dan tercatat pada penjualan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('product-card-Matcha Latte')));
    await tester.pumpAndSettle();
    final paymentStep = find.byKey(const ValueKey('workflow-step-payment'));
    await tester.ensureVisible(paymentStep);
    await tester.tap(paymentStep);
    await tester.pumpAndSettle();

    for (final method in ['QRIS', 'DANA', 'Bank BCA', 'Bank BSI', 'Tunai']) {
      expect(find.byKey(ValueKey('payment-method-$method')), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('payment-method-QRIS')));
    await tester.pump();
    expect(find.byKey(const ValueKey('qris-payment-card')), findsOneWidget);
    expect(find.byKey(const ValueKey('qris-payment-image')), findsOneWidget);
    expect(find.text('Scan QRIS untuk membayar'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('payment-method-DANA')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('payment-account-085888475437')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('payment-method-Bank BCA')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('payment-account-7236157231')),
      findsOneWidget,
    );
    expect(find.text('Atas nama RIZQI RAMADHAN'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('payment-method-Bank BSI')));
    await tester.pump();
    expect(
      find.byKey(const ValueKey('payment-account-72352871001')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('payment-method-QRIS')));
    await tester.pump();

    expect(find.byKey(const ValueKey('cash-received-field')), findsNothing);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('complete-payment-button')),
          )
          .onPressed,
      isNull,
    );

    final verification = find.byKey(const ValueKey('verify-noncash-payment'));
    await tester.ensureVisible(verification);
    await tester.tap(verification);
    await tester.pump();
    await tester.ensureVisible(
      find.byKey(const ValueKey('complete-payment-button')),
    );
    await tester.tap(find.byKey(const ValueKey('complete-payment-button')));
    await tester.pumpAndSettle();

    final transactions = await SalesStore.loadTransactions();
    expect(transactions, hasLength(1));
    expect(transactions.single.paymentMethod, 'QRIS');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Pengeluaran dapat dicatat, diedit, dan dihapus', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: ManajemenPage()));
    await tester.pumpAndSettle();
    final createButton = find.byKey(const ValueKey('create-expense-button'));
    await tester.ensureVisible(createButton);
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('expense-description-field')),
      'Belanja biji kopi',
    );
    await tester.enterText(
      find.byKey(const ValueKey('expense-amount-field')),
      '150000',
    );
    await tester.tap(find.byKey(const ValueKey('save-expense-button')));
    await tester.pumpAndSettle();

    var expenses = await ExpenseStore.loadExpenses();
    expect(expenses, hasLength(1));
    expect(expenses.single.description, 'Belanja biji kopi');
    expect(expenses.single.amount, 150000);
    final expenseId = expenses.single.id;

    final editButton = find.byKey(ValueKey('edit-expense-$expenseId'));
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('expense-description-field')),
      'Belanja kopi edit',
    );
    await tester.enterText(
      find.byKey(const ValueKey('expense-amount-field')),
      '200000',
    );
    await tester.tap(find.byKey(const ValueKey('save-expense-button')));
    await tester.pumpAndSettle();

    expenses = await ExpenseStore.loadExpenses();
    expect(expenses.single.description, 'Belanja kopi edit');
    expect(expenses.single.amount, 200000);

    final deleteButton = find.byKey(ValueKey('delete-expense-$expenseId'));
    await tester.ensureVisible(deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('confirm-delete-expense-$expenseId')));
    await tester.pumpAndSettle();

    expect(await ExpenseStore.loadExpenses(), isEmpty);
    expect(find.text('Belum ada pengeluaran'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Halaman Menu dapat membuat, mengedit, dan menghapus menu', (
    tester,
  ) async {
    final originalProducts = List<MenuProduct>.of(menuProducts);
    addTearDown(() {
      menuProducts
        ..clear()
        ..addAll(originalProducts);
    });
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('workflow-step-menu')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('edit-menu-Matcha Latte')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('upload-menu-image-button')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('menu-product-name-field')),
      'Matcha Latte Edit',
    );
    await tester.enterText(
      find.byKey(const ValueKey('menu-product-price-field')),
      '29000',
    );
    await tester.tap(find.byKey(const ValueKey('save-menu-product-button')));
    await tester.pumpAndSettle();
    expect(find.text('Matcha Latte Edit'), findsOneWidget);
    expect(find.text('Rp29.000'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('create-menu-button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('upload-menu-image-button')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('menu-product-name-field')),
      'Menu Tes',
    );
    await tester.enterText(
      find.byKey(const ValueKey('menu-product-price-field')),
      '12000',
    );
    await tester.tap(find.byKey(const ValueKey('save-menu-product-button')));
    await tester.pumpAndSettle();
    expect(find.text('Menu Tes'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('delete-menu-Menu Tes')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('confirm-delete-menu-Menu Tes')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Menu Tes'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('menu-page-back')));
    await tester.pumpAndSettle();
    expect(find.text('Matcha Latte Edit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Form create dan edit responsif di layar mobile', (tester) async {
    final originalProducts = List<MenuProduct>.of(menuProducts);
    addTearDown(() {
      menuProducts
        ..clear()
        ..addAll(originalProducts);
    });
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );
    await tester.tap(find.byKey(const ValueKey('workflow-step-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('create-menu-button')));
    await tester.pumpAndSettle();

    tester.view.viewInsets = const FakeViewPadding(bottom: 250);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('save-menu-product-button')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.enterText(
      find.byKey(const ValueKey('menu-product-name-field')),
      'Menu Mobile',
    );
    await tester.enterText(
      find.byKey(const ValueKey('menu-product-price-field')),
      '15000',
    );
    await tester.tap(find.byKey(const ValueKey('save-menu-product-button')));
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();

    final editButton = find.byKey(const ValueKey('edit-menu-Menu Mobile'));
    await tester.ensureVisible(editButton);
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    expect(find.text('Edit menu'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('save-menu-product-button')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Dashboard menyesuaikan layout POS pada layar desktop', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1552, 776);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(home: DashboardPage(role: UserRole.admin)),
    );

    expect(find.text('Ringkasan Order'), findsOneWidget);
    expect(find.text('PEMESANAN'), findsOneWidget);
    expect(find.text('MENU'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Daftar sekarang membuka dashboard setelah form valid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: RegisterPage(authService: authService)),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Rizqi');
    await tester.enterText(fields.at(1), 'rizqi@example.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    await tester.tap(find.text('Daftar sekarang'));
    await tester.pumpAndSettle();

    expect(authService.registeredEmail, 'rizqi@example.com');
    expect(find.text('Ringkasan Order'), findsOneWidget);
  });

  testWidgets('Daftar dengan Google membuka dashboard', (tester) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: RegisterPage(authService: authService)),
    );

    final googleButton = find.byKey(const ValueKey('register-google-sign-in'));
    await tester.ensureVisible(googleButton);
    await tester.tap(googleButton);
    await tester.pumpAndSettle();

    expect(authService.googleSignInCalled, isTrue);
    expect(find.text('Ringkasan Order'), findsOneWidget);
  });

  testWidgets('Pendaftaran admin diizinkan untuk email dalam allowlist', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: RegisterPage(authService: authService)),
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Rizqi');
    await tester.enterText(fields.at(1), 'Rizqi@gmail.com');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    final roleField = find.byKey(const ValueKey('register-role-field'));
    await tester.ensureVisible(roleField);
    await tester.tap(roleField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Admin').last);
    await tester.pumpAndSettle();

    final registerButton = find.text('Daftar sekarang');
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(authService.registeredEmail, 'Rizqi@gmail.com');
    expect(find.text('Ringkasan Order'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('workflow-step-management')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({this.role = UserRole.customer});

  final UserRole role;
  String? registeredEmail;
  bool signOutCalled = false;
  bool googleSignInCalled = false;

  @override
  Future<void> register({
    required String displayName,
    required String email,
    required String password,
  }) async {
    registeredEmail = email;
  }

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    return AuthSession(displayName: 'Rizqi', role: role);
  }

  @override
  Future<AuthSession> signInWithGoogle() async {
    googleSignInCalled = true;
    return AuthSession(displayName: 'Rizqi Google', role: role);
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }
}
