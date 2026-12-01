// ignore_for_file: file_names

import 'package:flutter/material.dart';

import 'auth_service.dart';
import 'dashboard.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.authService});

  final AuthService? authService;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _registerCardKey = GlobalKey();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _showPassword = false;
  bool _showConfirmation = false;
  bool _acceptedTerms = false;
  bool _submitted = false;
  bool _isSubmitting = false;
  UserRole _selectedRole = UserRole.customer;

  void _focusRegisterForm() {
    final registerCardContext = _registerCardKey.currentContext;
    if (registerCardContext == null) return;

    Scrollable.ensureVisible(
      registerCardContext,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.sizeOf(context).width >= 900;

    return Scaffold(
      backgroundColor: const Color(0xFF171713),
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
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF2B271F), Color(0xFF151A18)],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    const Color(0xFF111A38).withValues(alpha: 0.84),
                    const Color(0xFF111A38).withValues(alpha: 0.55),
                    const Color(0xFF111A38).withValues(alpha: 0.38),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: isDesktop
                ? Column(
                    children: [
                      _buildHeader(isDesktop),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(
                              flex: 58,
                              child: Padding(
                                padding: const EdgeInsets.only(left: 64),
                                child: Center(child: _buildHero()),
                              ),
                            ),
                            Expanded(
                              flex: 42,
                              child: Center(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 20,
                                    horizontal: 18,
                                  ),
                                  child: _buildRegisterCard(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      const verticalPadding = 20.0;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: verticalPadding,
                        ),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight -
                                verticalPadding * 2,
                          ),
                          child: Center(child: _buildRegisterCard()),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(bool isDesktop) {
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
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
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Text(
          'KOPI-BOY',
          style: TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
    final buttons = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildHeaderButton(
          label: 'Login',
          isDesktop: isDesktop,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 6),
        _buildHeaderButton(
          label: 'Daftar',
          isDesktop: isDesktop,
          onPressed: _focusRegisterForm,
        ),
      ],
    );

    return Container(
      height: isDesktop ? 72 : null,
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 82 : 20),
      decoration: BoxDecoration(
        color: const Color(0xFF171C35).withValues(alpha: 0.72),
        border: const Border(bottom: BorderSide(color: Color(0x22FFFFFF))),
      ),
      child: isDesktop
          ? Row(children: [brand, const Spacer(), buttons])
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  brand,
                  const SizedBox(height: 12),
                  Align(alignment: Alignment.centerRight, child: buttons),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderButton({
    required String label,
    required bool isDesktop,
    required VoidCallback onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFF1BE83),
        foregroundColor: const Color(0xFF3A2520),
        padding: isDesktop
            ? const EdgeInsets.symmetric(horizontal: 22, vertical: 15)
            : const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: isDesktop ? null : 12,
        ),
      ),
    );
  }

  Widget _buildHero() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 520),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'KOPI PILIHAN · SUASANA HANGAT · CERITA BARU',
            style: TextStyle(
              color: Color(0xFFF1B55F),
              fontSize: 11,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Mulai cerita baru',
            style: TextStyle(
              color: Colors.white,
              fontSize: MediaQuery.sizeOf(context).width < 600 ? 34 : 48,
              height: 1.08,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'bersama KOPI-BOY',
            style: TextStyle(
              color: Color(0xFFF7A967),
              fontSize: 35,
              height: 1.25,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Buat akun untuk menemukan kopi favorit dan '
            'menikmati suasana yang selalu terasa akrab.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 15,
              height: 1.55,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterCard() {
    final availableWidth = MediaQuery.sizeOf(context).width - 40;
    return Container(
      key: _registerCardKey,
      width: availableWidth < 410 ? availableWidth : 410,
      padding: const EdgeInsets.fromLTRB(34, 28, 34, 24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFC),
        borderRadius: BorderRadius.circular(7),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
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
              'Buat akun baru',
              style: TextStyle(
                color: Color(0xFF171717),
                fontSize: 27,
                height: 1.15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Daftar untuk mulai menikmati Kopi-Boy.',
              style: TextStyle(color: Color(0xFF858585), fontSize: 13),
            ),
            const SizedBox(height: 20),
            _fieldLabel('Nama lengkap'),
            const SizedBox(height: 7),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration('Nama kamu'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama lengkap wajib diisi'
                  : null,
            ),
            const SizedBox(height: 13),
            _fieldLabel('Email'),
            const SizedBox(height: 7),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration('nama@email.com'),
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Email wajib diisi';
                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
                  return 'Masukkan alamat email yang valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 13),
            _fieldLabel('Password'),
            const SizedBox(height: 7),
            TextFormField(
              controller: _passwordController,
              obscureText: !_showPassword,
              textInputAction: TextInputAction.next,
              decoration: _inputDecoration('Minimal 8 karakter').copyWith(
                suffixIcon: _visibilityButton(_showPassword, () {
                  setState(() => _showPassword = !_showPassword);
                }),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Password wajib diisi';
                }
                if (value.length < 8) return 'Password minimal 8 karakter';
                return null;
              },
            ),
            const SizedBox(height: 13),
            _fieldLabel('Konfirmasi password'),
            const SizedBox(height: 7),
            TextFormField(
              obscureText: !_showConfirmation,
              textInputAction: TextInputAction.done,
              decoration: _inputDecoration('Ulangi password').copyWith(
                suffixIcon: _visibilityButton(_showConfirmation, () {
                  setState(() => _showConfirmation = !_showConfirmation);
                }),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Konfirmasi password wajib diisi';
                }
                if (value != _passwordController.text) {
                  return 'Password belum sama';
                }
                return null;
              },
            ),
            const SizedBox(height: 13),
            _fieldLabel('Role akun'),
            const SizedBox(height: 7),
            DropdownButtonFormField<UserRole>(
              key: const ValueKey('register-role-field'),
              initialValue: _selectedRole,
              decoration: _inputDecoration('Pilih role'),
              items: const [
                DropdownMenuItem(
                  value: UserRole.customer,
                  child: Text('Pelanggan'),
                ),
                DropdownMenuItem(value: UserRole.admin, child: Text('Admin')),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (role) {
                      if (role != null) setState(() => _selectedRole = role);
                    },
            ),
            const SizedBox(height: 6),
            const Text(
              'Role Admin hanya tersedia untuk email dalam daftar admin '
              'aplikasi.',
              style: TextStyle(
                color: Color(0xFF777777),
                fontSize: 11,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: Checkbox(
                    value: _acceptedTerms,
                    activeColor: const Color(0xFFC67F3E),
                    onChanged: (value) {
                      setState(() => _acceptedTerms = value ?? false);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Text(
                      'Saya setuju dengan syarat dan ketentuan yang berlaku.',
                      style: TextStyle(
                        color: Color(0xFF777777),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_submitted && !_acceptedTerms)
              const Padding(
                padding: EdgeInsets.only(left: 32, top: 3),
                child: Text(
                  'Persetujuan wajib untuk membuat akun.',
                  style: TextStyle(color: Color(0xFFB3261E), fontSize: 11),
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: FilledButton(
                onPressed: _isSubmitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC67F3E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Daftar sekarang',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: OutlinedButton(
                      key: const ValueKey('register-google-sign-in'),
                      onPressed: _isSubmitting ? null : _signUpWithGoogle,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF3A3A3A),
                        side: const BorderSide(color: Color(0xFFD5D5D5)),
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
                              'Daftar dengan Google',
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
            const SizedBox(height: 18),
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun? ',
                    style: TextStyle(color: Color(0xFF9A9A9A), fontSize: 12),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFC57943),
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Masuk di sini',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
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

  Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        color: Color(0xFF171717),
        fontSize: 12,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _visibilityButton(bool visible, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        size: 19,
        color: const Color(0xFFA3A3A3),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF858585), fontSize: 13),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      errorStyle: const TextStyle(fontSize: 11),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFDADADA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFC67F3E), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFB3261E)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: const BorderSide(color: Color(0xFFB3261E), width: 1.5),
      ),
    );
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid || !_acceptedTerms) return;

    final accountRole = roleForEmail(_emailController.text);
    if (_selectedRole != accountRole) {
      final expectedRole = accountRole == UserRole.admin
          ? 'Admin'
          : 'Pelanggan';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Email ini hanya diizinkan menggunakan role $expectedRole.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final authService = widget.authService ?? FirebaseAuthService();
      await authService.register(
        displayName: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => DashboardPage(
            userName: _nameController.text.trim(),
            role: accountRole,
            authService: authService,
          ),
        ),
      );
    } on AuthFailure catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _signUpWithGoogle() async {
    setState(() => _isSubmitting = true);
    try {
      final authService = widget.authService ?? FirebaseAuthService();
      final session = await authService.signInWithGoogle();
      if (!mounted) return;

      if (session.role != _selectedRole) {
        await authService.signOut();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Role yang dipilih tidak sesuai dengan role akun Google.',
            ),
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
