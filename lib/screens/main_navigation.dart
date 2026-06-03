// lib/screens/main_navigation.dart
import 'package:flutter/material.dart';
import '../models/motor_model.dart';
import '../services/data_service.dart';
import '../services/notification_service.dart';
import 'home_screen.dart';
import 'riwayat_screen.dart';
import 'pengaturan_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final _dataService = DataService();
  MotorModel? _motor;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final motor = await _dataService.loadData();
    setState(() {
      _motor = motor;
      _loading = false;
    });
    // Cek notifikasi
    final perluGanti = motor.parts
        .where((p) => p.perluGanti(motor.kmSekarang))
        .map((p) => p.nama)
        .toList();
    NotificationService.cekDanKirimNotifikasi(partPerluGanti: perluGanti);
  }

  Future<void> _tandaiGanti(part) async {
    await _dataService.tandaiSudahGanti(part, _motor!.kmSekarang);
    await _dataService.saveParts(_motor!.parts);
    setState(() {});
  }

  Future<void> _updateKm(int km) async {
    await _dataService.saveKm(km);
    setState(() => _motor!.kmSekarang = km);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A0F),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('🏍️', style: TextStyle(fontSize: 56)),
              SizedBox(height: 16),
              CircularProgressIndicator(color: Color(0xFFE53935)),
            ],
          ),
        ),
      );
    }

    final motor = _motor!;
    final screens = [
      HomeScreen(
        motor: motor,
        onUpdateKm: _updateKm,
        onTandaiGanti: _tandaiGanti,
      ),
      RiwayatScreen(parts: motor.parts),
      PengaturanScreen(
        motor: motor,
        dataService: _dataService,
        onSaved: _loadData,
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    const activeColor = Color(0xFFE53935);
    const inactiveColor = Color(0xFF5A5A6E);
    const bgColor = Color(0xFF12121A);

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: const Border(
          top: BorderSide(color: Color(0xFF1E1E2E), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _navItem(0, Icons.speed_rounded, 'Dashboard', activeColor,
                  inactiveColor),
              _navItem(1, Icons.history_rounded, 'Riwayat', activeColor,
                  inactiveColor),
              _navItem(2, Icons.tune_rounded, 'Pengaturan', activeColor,
                  inactiveColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label, Color activeColor,
      Color inactiveColor) {
    final isActive = _currentIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _currentIndex = index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? activeColor.withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icon,
                  color: isActive ? activeColor : inactiveColor,
                  size: 24,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: isActive ? activeColor : inactiveColor,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
