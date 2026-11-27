import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/models/user_model.dart';
import 'main_shell.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  // Login controllers
  final _loginEmailCtrl = TextEditingController();
  final _loginPasswordCtrl = TextEditingController();
  bool _loginPasswordVisible = false;

  // Register controllers
  final _regNameCtrl = TextEditingController();
  final _regEmailCtrl = TextEditingController();
  final _regPasswordCtrl = TextEditingController();
  final _regConfirmCtrl = TextEditingController();
  bool _regPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailCtrl.dispose();
    _loginPasswordCtrl.dispose();
    _regNameCtrl.dispose();
    _regEmailCtrl.dispose();
    _regPasswordCtrl.dispose();
    _regConfirmCtrl.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final email = _loginEmailCtrl.text.trim();
    final password = _loginPasswordCtrl.text;

    if (email.isEmpty || password.isEmpty) {
      _showSnack('Email dan password tidak boleh kosong', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiClient().dio.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (!mounted) return;
      final data = response.data as Map<String, dynamic>;
      final userMap = Map<String, dynamic>.from(data['user'] as Map);
      userMap['token'] = data['token'];

      final user = UserModel.fromJson(userMap);
      ApiClient().setToken(user.token);

      setState(() => _isLoading = false);
      _goToMain(user);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack(_extractDioError(e, 'Email atau password salah, atau akun belum terdaftar.'), isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Terjadi kesalahan: $e', isError: true);
    }
  }

  void _handleRegister() async {
    final name = _regNameCtrl.text.trim();
    final email = _regEmailCtrl.text.trim();
    final password = _regPasswordCtrl.text;
    final confirm = _regConfirmCtrl.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      _showSnack('Semua field wajib diisi', isError: true);
      return;
    }
    if (password != confirm) {
      _showSnack('Password dan konfirmasi tidak cocok', isError: true);
      return;
    }
    if (password.length < 6) {
      _showSnack('Password minimal 6 karakter', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final response = await ApiClient().dio.post(
        ApiEndpoints.register,
        data: {
          'name': name,
          'email': email,
          'password': password,
          'password_confirmation': confirm,
        },
      );

      if (!mounted) return;
      final data = response.data as Map<String, dynamic>;
      final userMap = Map<String, dynamic>.from(data['user'] as Map);
      userMap['token'] = data['token'];

      final user = UserModel.fromJson(userMap);
      ApiClient().setToken(user.token);

      setState(() => _isLoading = false);
      _showSnack('Akun berhasil dibuat! Selamat datang, ${user.name} ✨');
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) _goToMain(user);
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack(_extractDioError(e, 'Registrasi gagal. Periksa kembali data Anda.'), isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Terjadi kesalahan: $e', isError: true);
    }
  }

  String _extractDioError(DioException e, String fallback) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return 'Tidak dapat terhubung ke server. Pastikan Laravel server aktif.';
    }
    final data = e.response?.data;
    if (data is Map<String, dynamic>) {
      if (data['errors'] is Map) {
        final errors = data['errors'] as Map;
        if (errors.isNotEmpty) {
          final firstVal = errors.values.first;
          if (firstVal is List && firstVal.isNotEmpty) {
            return firstVal.first.toString();
          }
        }
      }
      if (data['message'] != null) {
        return data['message'].toString();
      }
    }
    return fallback;
  }

  void _goToMain(UserModel user) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainShell(user: user)),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WarmBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Logo + Judul
                const Icon(Icons.checkroom_rounded,
                    size: 52, color: AppColors.textPrimary),
                const SizedBox(height: 16),
                const Text(
                  'OutfitKu',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Welcome Back!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Masuk untuk melanjutkan\nperjalanan gaya kamu ✨',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 28),

                // Tab: Login / Daftar
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(4),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: AppColors.textSecondary,
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: const [
                      Tab(text: 'Login'),
                      Tab(text: 'Daftar'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Form Content
                SizedBox(
                  height: 340,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildLoginForm(),
                      _buildRegisterForm(),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tombol Masuk / Daftar
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (_, __) {
                    final isLogin = _tabController.index == 0;
                    return ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : (isLogin ? _handleLogin : _handleRegister),
                      child: _isLoading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(isLogin ? 'Masuk' : 'Buat Akun'),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Link bawah
                AnimatedBuilder(
                  animation: _tabController,
                  builder: (_, __) {
                    final isLogin = _tabController.index == 0;
                    return GestureDetector(
                      onTap: () => _tabController.animateTo(isLogin ? 1 : 0),
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                          children: [
                            TextSpan(
                              text: isLogin
                                  ? 'Belum punya akun? '
                                  : 'Sudah punya akun? ',
                            ),
                            TextSpan(
                              text: isLogin ? 'Daftar' : 'Login',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                            const TextSpan(text: ' di sini'),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return Column(
      children: [
        TextFormField(
          controller: _loginEmailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'Email atau Username',
            prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 14),
        TextFormField(
          controller: _loginPasswordCtrl,
          obscureText: !_loginPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _loginPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textMuted,
              ),
              onPressed: () => setState(
                  () => _loginPasswordVisible = !_loginPasswordVisible),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {},
            child: const Text(
              'Lupa Password?',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterForm() {
    return Column(
      children: [
        TextFormField(
          controller: _regNameCtrl,
          decoration: const InputDecoration(
            hintText: 'Nama Lengkap',
            prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _regEmailCtrl,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            hintText: 'Email',
            prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _regPasswordCtrl,
          obscureText: !_regPasswordVisible,
          decoration: InputDecoration(
            hintText: 'Password',
            prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _regPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
                color: AppColors.textMuted,
              ),
              onPressed: () =>
                  setState(() => _regPasswordVisible = !_regPasswordVisible),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _regConfirmCtrl,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Konfirmasi Password',
            prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
          ),
        ),
      ],
    );
  }
}
