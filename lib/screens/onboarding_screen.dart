// lib/screens/onboarding_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _page = 0;

  // Step 2 controllers
  final _namaCtrl = TextEditingController();
  final _platCtrl = TextEditingController();
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _obscure = true;
  bool _saving = false;
  final _formKey = GlobalKey<FormState>();

  final _pages = const [
    _InfoPage(
      icon: '🏍️',
      title: 'Pantau Motor\nKapan Saja',
      subtitle:
          'Lacak kondisi semua part motormu berdasarkan kilometer. Tidak ada lagi part yang terlewat!',
    ),
    _InfoPage(
      icon: '⚠️',
      title: 'Notifikasi\nServis Tepat Waktu',
      subtitle:
          'Dapatkan peringatan otomatis ketika part motormu sudah waktunya diganti.',
    ),
    _InfoPage(
      icon: '📋',
      title: 'Riwayat\nServis Lengkap',
      subtitle:
          'Semua catatan penggantian tersimpan rapi. Mudah dicek kapan pun kamu butuhkan.',
    ),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    _namaCtrl.dispose();
    _platCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _selesai() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_done', true);
    await prefs.setString('nama_motor', _namaCtrl.text.trim());
    await prefs.setString('plat_nomor', _platCtrl.text.trim());
    await prefs.setString('username', _userCtrl.text.trim());
    await prefs.setString('password', _passCtrl.text);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const LoginScreen(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
        child: Column(
          children: [
            // Progress dots
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                children: List.generate(
                  _pages.length + 1,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.only(right: 6),
                    width: _page == i ? 24 : 8,
                    height: 4,
                    decoration: BoxDecoration(
                      color:
                          _page == i ? const Color(0xFFE53935) : Colors.white12,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),

            // Pages
            Expanded(
              child: PageView(
                controller: _pageCtrl,
                onPageChanged: (i) => setState(() => _page = i),
                children: [
                  ..._pages.map((p) => _buildInfoPage(p)),
                  _buildSetupPage(),
                ],
              ),
            ),

            // Bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving
                      ? null
                      : () {
                          if (_page < _pages.length) {
                            _pageCtrl.nextPage(
                              duration: const Duration(milliseconds: 400),
                              curve: Curves.easeInOut,
                            );
                          } else {
                            _selesai();
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 8,
                    shadowColor: const Color(0xFFE53935).withOpacity(0.4),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2.5))
                      : Text(
                          _page < _pages.length ? 'LANJUT' : 'MULAI SEKARANG',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              fontSize: 14),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoPage(_InfoPage p) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFF12121A),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                  color: const Color(0xFFE53935).withOpacity(0.3), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFE53935).withOpacity(0.15),
                  blurRadius: 30,
                )
              ],
            ),
            child: Center(
                child: Text(p.icon, style: const TextStyle(fontSize: 52))),
          ),
          const SizedBox(height: 40),
          Text(
            p.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w900,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            p.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white38,
              fontSize: 14,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'SETUP\nAKUN & MOTOR',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w900,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Isi sekali, simpan selamanya.',
              style: TextStyle(color: Colors.white38, fontSize: 13),
            ),
            const SizedBox(height: 28),
            _label('DATA MOTOR'),
            const SizedBox(height: 10),
            _field(_namaCtrl, 'Nama Motor', '🏍️  Honda Vario 125',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Wajib diisi' : null),
            const SizedBox(height: 12),
            _field(_platCtrl, 'Plat Nomor', '🔖  B 1234 XYZ',
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Wajib diisi' : null),
            const SizedBox(height: 24),
            _label('AKUN LOGIN'),
            const SizedBox(height: 10),
            _field(_userCtrl, 'Username', '👤  username kamu',
                validator: (v) =>
                    (v == null || v.length < 3) ? 'Min. 3 karakter' : null),
            const SizedBox(height: 12),
            _field(_passCtrl, 'Password', '🔒  password kamu',
                obscure: _obscure,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    color: Colors.white38,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
                validator: (v) =>
                    (v == null || v.length < 4) ? 'Min. 4 karakter' : null),
            const SizedBox(height: 8),
            const Text(
              '⚠  Password disimpan lokal di perangkat ini.',
              style: TextStyle(color: Colors.white24, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Row(
        children: [
          Container(
              width: 3,
              height: 12,
              color: const Color(0xFFE53935),
              margin: const EdgeInsets.only(right: 8)),
          Text(text,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
        ],
      );

  Widget _field(
    TextEditingController ctrl,
    String label,
    String hint, {
    bool obscure = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white12, fontSize: 13),
        labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
        suffixIcon: suffixIcon,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2E2E3E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.orange),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.orange, width: 1.5),
        ),
        filled: true,
        fillColor: const Color(0xFF12121A),
      ),
    );
  }
}

class _InfoPage {
  final String icon, title, subtitle;
  const _InfoPage(
      {required this.icon, required this.title, required this.subtitle});
}
