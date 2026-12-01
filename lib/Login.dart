// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'Register.dart';
import 'auth_service.dart';
import 'dashboard.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KOPI - BOY',
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.authService});

  final AuthService? authService;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _lihatPassword = false;
  bool _isSigningIn = false;
  UserRole _selectedRole = UserRole.customer;
  final _loginCardKey = GlobalKey();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _openRegister() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const RegisterPage()));
  }

  void _focusLoginForm() {
    final loginCardContext = _loginCardKey.currentContext;
    if (loginCardContext == null) return;

    Scrollable.ensureVisible(
      loginCardContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email dan password wajib diisi.')),
      );
      return;
    }

    setState(() => _isSigningIn = true);
    try {
      final authService = widget.authService ?? FirebaseAuthService();
      final session = await authService.signIn(
        email: email,
        password: password,
      );
      if (!mounted) return;

      if (session.role != _selectedRole) {
        await authService.signOut();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Role yang dipilih tidak sesuai dengan role akun.'),
          ),
        );
        return;
      }

      final fallbackName = email.split('@').first;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DashboardPage(
            userName: session.displayName?.isNotEmpty == true
                ? session.displayName!
                : fallbackName,
            role: session.role,
            authService: authService,
          ),
        ),
      );
    } on AuthFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isSigningIn = true);
    try {
      final authService = widget.authService ?? FirebaseAuthService();
      final session = await authService.signInWithGoogle();
      if (!mounted) return;

      if (session.role != _selectedRole) {
        await authService.signOut();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Role yang dipilih tidak sesuai dengan role akun Google.'),
          ),
        );
        return;
      }

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DashboardPage(
            userName: session.displayName?.isNotEmpty == true
                ? session.displayName!
                : 'Pengguna',
            role: session.role,
            authService: authService,
          ),
        ),
      );
    } on AuthFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isSigningIn = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isDesktop = size.width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFF171713),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1445116572660-236099ec97a0'
              '?auto=format&fit=crop&w=2000&q=85',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2B271F), Color(0xFF151A18)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF111A38).withValues(alpha: 0.82),
                    const Color(0xFF111A38).withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                  stops: const [0, 0.58, 1],
                ),
              ),
            ),
          ),
          if (isDesktop) _buildHeader(),
          SafeArea(
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(
                        flex: 58,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 13.5),
                          child: Align(
                            alignment: Alignment.center,
                            child: _buildHero(),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 42,
                        child: Align(
                          alignment: Alignment.center,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 16),
                            child: _buildLoginCard(),
                          ),
                        ),
                      ),
                    ],
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    child: Column(
                      children: [
                        _buildMobileHeader(),
                        const SizedBox(height: 28),
                        _buildHero(),
                        const SizedBox(height: 28),
                        _buildLoginCard(),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      height: 72,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF171C35).withValues(alpha: 0.72),
          border: const Border(bottom: BorderSide(color: Color(0x22FFFFFF))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 82),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFC8A39A)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                'assets/kopi_boy_logo.jpg',
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KEDAI',
                  style: TextStyle(
                    color: Color(0xFFD8BBA3),
                    fontSize: 9,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'KOPI-BOY',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const Spacer(),
            TextButton(
              onPressed: () {},
              child: const Text(
                'Beranda',
                style: TextStyle(
                  color: Color(0xFFBFC4D3),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: _focusLoginForm,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF1BE83),
                foregroundColor: const Color(0xFF3A2520),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                'Login',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: _openRegister,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFF1BE83),
                foregroundColor: const Color(0xFF3A2520),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              child: const Text(
                'Daftar',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileHeader() {
    final isNarrow = MediaQuery.sizeOf(context).width < 500;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF1F2A3D),
            border: Border.all(color: const Color(0xFFC8A39A)),
          ),
          alignment: Alignment.center,
          child: const Text(
            'KB',
            style: TextStyle(
              color: Color(0xFFF0C9A6),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'KOPI-BOY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );

    final loginButton = FilledButton(
      onPressed: _focusLoginForm,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFF1BE83),
        foregroundColor: const Color(0xFF3A2520),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      child: const Text(
        'Login',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );
    final registerButton = FilledButton(
      onPressed: _openRegister,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFF1BE83),
        foregroundColor: const Color(0xFF3A2520),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      child: const Text(
        'Daftar',
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
      ),
    );

    if (isNarrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [brand]),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [loginButton, const SizedBox(width: 6), registerButton],
          ),
        ],
      );
    }

    return Row(
      children: [
        brand,
        const Spacer(),
        loginButton,
        const SizedBox(width: 6),
        registerButton,
      ],
    );
  }

  Widget _buildHero() {
    final isMobile = MediaQuery.sizeOf(context).width < 900;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'KOPI PILIHAN · SUASANA HANGAT · CERITA BARU',
            style: TextStyle(
              color: const Color(0xFFF1B55F),
              fontSize: isMobile ? 10 : 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Selamat datang di',
            style: TextStyle(
              color: Colors.white,
              fontSize: isMobile ? 38 : 49,
              height: 1.05,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            'KOPI-BOY',
            style: TextStyle(
              color: const Color(0xFFF7A967),
              fontFamily: 'cursive',
              fontSize: isMobile ? 38 : 54,
              height: 1.15,
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Tempat terbaik untuk menikmati kopi pilihan, menu\n'
            'favorit, dan suasana yang selalu terasa akrab.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: isMobile ? 15 : 16,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCard() {
    final isMobile = MediaQuery.sizeOf(context).width < 900;
    return Container(
      key: _loginCardKey,
      width: isMobile ? double.infinity : 390,
      constraints: const BoxConstraints(maxWidth: 390),
      padding: const EdgeInsets.fromLTRB(36, 34, 36, 30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'AKUN KOPI-BOY',
            style: TextStyle(
              color: Color(0xFFC57943),
              fontSize: 10,
              letterSpacing: 1.7,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Masuk ke akun',
            style: TextStyle(
              color: Color(0xFF171717),
              fontSize: 27,
              height: 1.15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Silakan masuk untuk melanjutkan.',
            style: TextStyle(color: Color(0xFF858585), fontSize: 13),
          ),
          const SizedBox(height: 24),
          const Text(
            'Email',
            style: TextStyle(
              color: Color(0xFF171717),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration('Rizqi@gmail.com'),
          ),
          const SizedBox(height: 18),
          const Text(
            'Password',
            style: TextStyle(
              color: Color(0xFF171717),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _passwordController,
            obscureText: !_lihatPassword,
            decoration: _inputDecoration('•••••••').copyWith(
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() => _lihatPassword = !_lihatPassword);
                },
                icon: Icon(
                  _lihatPassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 19,
                  color: const Color(0xFFA3A3A3),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<UserRole>(
            key: const ValueKey('login-role-field'),
            initialValue: _selectedRole,
            decoration: _inputDecoration('Pilih role'),
            items: const [
              DropdownMenuItem(
                value: UserRole.customer,
                child: Text('Pelanggan'),
              ),
              DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
            ],
            onChanged: _isSigningIn
                ? null
                : (role) {
                    if (role != null) setState(() => _selectedRole = role);
                  },
          ),
          const SizedBox(height: 12),
          const Text(
            'Akun Admin hanya dapat menggunakan email yang ada di daftar '
            'admin aplikasi.',
            style: TextStyle(
              color: Color(0xFF777777),
              fontSize: 12,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: _isSigningIn ? null : _signIn,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFC67F3E),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: _isSigningIn
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Masuk sekarang',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: Divider(color: Color(0xFFDDDDDD))),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'atau',
                  style: TextStyle(color: Color(0xFFA0A0A0), fontSize: 11),
                ),
              ),
              Expanded(child: Divider(color: Color(0xFFDDDDDD))),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton(
              onPressed: _isSigningIn ? null : _signInWithGoogle,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF3A3A3A),
                side: const BorderSide(color: Color(0xFFD5D5D5)),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              child: const FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'G',
                      style: TextStyle(
                        color: Color(0xFF4285F4),
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(width: 10),
                    Text(
                      'Masuk dengan Google',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 19),
          Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('register-link'),
                onTap: _openRegister,
                borderRadius: BorderRadius.circular(4),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Text.rich(
                    TextSpan(
                      text: 'Belum punya akun? ',
                      style: TextStyle(color: Color(0xFF9A9A9A), fontSize: 12),
                      children: [
                        TextSpan(
                          text: 'Daftar di sini',
                          style: TextStyle(
                            color: Color(0xFFC57943),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF3D3D3D), fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFDADADA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFC67F3E), width: 1.5),
      ),
    );
  }
}
