import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/services/api_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'andi.masyarakat@gmail.com');
  final _passwordController = TextEditingController(text: 'Password123!');
  bool _isLoading = false;

  void _handleLogin() async {
    setState(() => _isLoading = true);
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    try {
      final res = await ApiService.login(email, password);
      final role = res['user']?['role_name'] ?? 'Masyarakat';

      if (!mounted) return;
      if (role == 'Petugas') {
        Navigator.pushReplacementNamed(context, '/officer_home');
      } else {
        Navigator.pushReplacementNamed(context, '/citizen_home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login Gagal: $e'), backgroundColor: SipasColors.error),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _fillAccount(String email, String role) {
    setState(() {
      _emailController.text = email;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Akun demo $role terpilih'), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SipasColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              
              // Dua Badge Logo Resmi
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: SipasColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SipasColors.outlineVariant),
                    ),
                    child: Image.asset('assets/logo-pemkot.png', fit: BoxFit.contain),
                  ),
                  const SizedBox(width: 14),
                  Container(
                    width: 52,
                    height: 52,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: SipasColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SipasColors.outlineVariant),
                    ),
                    child: Image.asset('assets/logo-teknokrat.png', fit: BoxFit.contain),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Title Header
              Text(
                'SIPAS Kota Bandar Lampung',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: SipasColors.primary,
                  fontFamily: 'Plus Jakarta Sans',
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sistem Informasi Pengelolaan Sampah Cerdas Berbasis Web & Mobile',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: SipasColors.onSurfaceVariant),
              ),
              const SizedBox(height: 32),

              // Card Form
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: SipasColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: SipasColors.outlineVariant),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Masuk ke Akun Anda',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: SipasColors.onBackground),
                    ),
                    const SizedBox(height: 16),

                    // Email Field
                    const Text('Alamat Email', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.email_outlined, size: 20),
                        hintText: 'nama@domain.com',
                        filled: true,
                        fillColor: SipasColors.surfaceContainerLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Password Field
                    const Text('Kata Sandi', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        hintText: '••••••••',
                        filled: true,
                        fillColor: SipasColors.surfaceContainerLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SipasColors.primary,
                          foregroundColor: SipasColors.onPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          elevation: 1,
                        ),
                        child: _isLoading
                            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Masuk Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Demo Switcher Shortcuts
              const Text('Akun Pengujian Demo:', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: SipasColors.onSurfaceVariant)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _fillAccount('andi.masyarakat@gmail.com', 'Masyarakat'),
                    icon: const Icon(Icons.person, size: 16),
                    label: const Text('Masyarakat', style: TextStyle(fontSize: 11)),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => _fillAccount('budi.petugas@bandarlampungkota.go.id', 'Petugas Lapangan'),
                    icon: const Icon(Icons.cleaning_services, size: 16),
                    label: const Text('Petugas', style: TextStyle(fontSize: 11)),
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // Footer Wajib
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: SipasColors.outlineVariant, width: 0.8)),
                ),
                child: Column(
                  children: const [
                    Text(
                      'Copyright©2026 by Nama Novi Rahmadanti dan Dr. Erliyan Redy Susanto, M.Kom',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: SipasColors.onBackground),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Teknologi: Rust Axum • PostgreSQL + PostGIS • Flutter Multiplatform',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: SipasColors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

