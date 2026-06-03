// lib/screens/pengaturan_screen.dart
import 'package:flutter/material.dart';
import '../models/motor_model.dart';
import '../services/data_service.dart';

class PengaturanScreen extends StatefulWidget {
  final MotorModel motor;
  final DataService dataService;
  final VoidCallback onSaved;

  const PengaturanScreen({
    super.key,
    required this.motor,
    required this.dataService,
    required this.onSaved,
  });

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  late TextEditingController _namaCtrl;
  late TextEditingController _platCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(text: widget.motor.nama);
    _platCtrl = TextEditingController(text: widget.motor.platNomor);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _platCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    setState(() => _saving = true);
    await widget.dataService.saveInfoMotor(_namaCtrl.text, _platCtrl.text);
    widget.motor.nama = _namaCtrl.text;
    widget.motor.platNomor = _platCtrl.text;
    widget.onSaved();
    setState(() => _saving = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Row(
          children: [
            Icon(Icons.check_circle, color: Color(0xFF00E676)),
            SizedBox(width: 8),
            Text('Data motor berhasil disimpan!',
                style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        backgroundColor: const Color(0xFF1A2A1A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFF0A0A0F),
            automaticallyImplyLeading: false,
            title: const Row(
              children: [
                Icon(Icons.tune_rounded, color: Color(0xFFE53935), size: 20),
                SizedBox(width: 10),
                Text('PENGATUR',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      fontSize: 18,
                    )),
                Text('AN',
                    style: TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.w300,
                      letterSpacing: 3,
                      fontSize: 18,
                    )),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Motor info card
                  _sectionLabel('PROFIL MOTOR'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF12121A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF1E1E2E)),
                    ),
                    child: Column(
                      children: [
                        _inputField(
                            _namaCtrl, 'NAMA MOTOR', Icons.two_wheeler_rounded),
                        const SizedBox(height: 14),
                        _inputField(
                            _platCtrl, 'PLAT NOMOR', Icons.credit_card_rounded),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _saving ? null : _simpan,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFE53935),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: _saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Text('SIMPAN PERUBAHAN',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.5)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Interval list
                  _sectionLabel('INTERVAL SERVIS'),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF12121A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF1E1E2E)),
                    ),
                    child: Column(
                      children: widget.motor.parts
                          .asMap()
                          .entries
                          .map((e) => _IntervalTile(
                                part: e.value,
                                isLast: e.key == widget.motor.parts.length - 1,
                              ))
                          .toList(),
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) => Row(
        children: [
          Container(
              width: 3,
              height: 14,
              color: const Color(0xFFE53935),
              margin: const EdgeInsets.only(right: 10)),
          Text(label,
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
        ],
      );

  Widget _inputField(TextEditingController ctrl, String label, IconData icon) {
    return TextField(
      controller: ctrl,
      style: const TextStyle(
          color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(
            color: Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5),
        prefixIcon: Icon(icon, color: const Color(0xFFE53935), size: 18),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFF2E2E3E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE53935), width: 1.5),
        ),
        filled: true,
        fillColor: const Color(0xFF0A0A0F),
      ),
    );
  }
}

class _IntervalTile extends StatelessWidget {
  final dynamic part;
  final bool isLast;

  const _IntervalTile({required this.part, required this.isLast});

  String _fmt(int km) => km.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Text(part.ikon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  part.nama.toUpperCase(),
                  style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                      color: const Color(0xFFE53935).withOpacity(0.3)),
                ),
                child: Text(
                  '${_fmt(part.intervalKm)} KM',
                  style: const TextStyle(
                      color: Color(0xFFE53935),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          const Divider(height: 1, color: Color(0xFF1E1E2E), indent: 14),
      ],
    );
  }
}
