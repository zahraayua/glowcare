// ignore_for_file: non_constant_identifier_names
import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'register_page.dart';
import 'dashboard_page.dart';

// Warna tema pastel kecantikan
const _yellow = Color(0xFFFFE9A8);
const _rose = Color(0xFFF7B6CB);
const _roseDeep = Color(0xFFE98BAB);
const _plum = Color(0xFF5E3B4D);
const _plumLight = Color(0xFF9A7486);

const _headerGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [_yellow, _rose],
);

const _softShadow = [
  BoxShadow(color: Color(0x1A5E3B4D), blurRadius: 14, offset: Offset(0, 6)),
];

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  // Controller (nama sesuai contoh dosen: Cusername & Cpassword)
  final TextEditingController Cusername = TextEditingController();
  final TextEditingController Cpassword = TextEditingController();

  bool _obscure = true;

  @override
  void dispose() {
    Cusername.dispose();
    Cpassword.dispose();
    super.dispose();
  }

  void _login() {
    // Validasi form: input tidak boleh kosong
    if (!_formKey.currentState!.validate()) return;

    final user = UserStore.login(Cusername.text.trim(), Cpassword.text);
    if (user == null) {
      _showLoginError('Username atau password salah');
      return;
    }
    _openDashboard(user);
  }

  void _openDashboard(UserModel user) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DashboardPage(user: user)),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Selamat datang, ${user.fullName}!'),
        backgroundColor: const Color(0xFF81C784),
      ),
    );
  }

  void _showLoginError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE57373),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Page'),
        // Tombol kembali sesuai contoh dosen
        leading: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: _plum,
            shadowColor: Colors.transparent,
            elevation: 0,
            padding: EdgeInsets.zero,
            shape: const CircleBorder(),
          ),
          onPressed: () {
            // Halaman login adalah halaman awal, jadi pop hanya jika bisa
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
          child: const Icon(Icons.arrow_back),
        ),
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo (sesuai contoh dosen: assets/logo.png, height 80)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 30, 24, 36),
                decoration: const BoxDecoration(
                  gradient: _headerGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(50),
                    bottomRight: Radius.circular(50),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: _softShadow,
                      ),
                      child: Image.asset(
                        'assets/logo.png',
                        height: 80,
                        // Kalau logo belum ada, tampilkan ikon agar tidak error
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.spa, size: 64, color: _roseDeep),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'GlowCare',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: _plum,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const Text(
                      'Konsultasi Perawatan Wajah',
                      style: TextStyle(color: _plum),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Input username (sesuai contoh dosen)
              Container(
                padding: const EdgeInsets.only(right: 40, left: 40),
                child: TextFormField(
                  controller: Cusername,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    labelText: 'Username / Email',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Username/email tidak boleh kosong';
                    }
                    return null;
                  },
                ),
              ),
              // Input password (sesuai contoh dosen, ditambah controller)
              Container(
                padding: const EdgeInsets.only(right: 40, left: 40),
                margin: const EdgeInsets.only(bottom: 15, top: 10),
                child: TextFormField(
                  controller: Cpassword,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure ? Icons.visibility_off : Icons.visibility,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 200,
                height: 48,
                child: ElevatedButton(
                  onPressed: _login,
                  child: const Text('Login'),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Belum punya akun?',
                    style: TextStyle(color: _plumLight),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterPage()),
                      );
                    },
                    child: const Text(
                      'Register',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}