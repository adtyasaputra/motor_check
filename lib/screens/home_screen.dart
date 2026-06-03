// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import '../models/motor_model.dart';
import '../models/part_model.dart';

class HomeScreen extends StatelessWidget {
  final MotorModel motor;
  final Future<void> Function(int km) onUpdateKm;
  final Future<void> Function(PartModel part) onTandaiGanti;

  const HomeScreen({
    super.key,
    required this.motor,
    required this.onUpdateKm,
    required this.onTandaiGanti,
  });

  String _fmt(int km) => km.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    final perluGanti =
        motor.parts.where((p) => p.perluGanti(motor.kmSekarang)).toList();
    final aman =
        motor.parts.where((p) => !p.perluGanti(motor.kmSekarang)).toList();
    final pctSehat =
        motor.parts.isEmpty ? 1.0 : motor.jumlahAman / motor.parts.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: CustomScrollView(
        slivers: [
          // ── APP BAR ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: const Color(0xFF0A0A0F),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildDashboardHeader(context, pctSehat),
            ),
            title: const FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  Text('MOTO',
                      style: TextStyle(
                        color: Color(0xFFE53935),
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        letterSpacing: 3,
                      )),
                  Text('CHECK',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w300,
                        fontSize: 20,
                        letterSpacing: 3,
                      )),
                ],
              ),
            ),
          ),

          // ── STATS BAR ────────────────────────────────────
          SliverToBoxAdapter(
              child: _buildStatsBar(perluGanti.length, aman.length)),

          // ── PERLU GANTI ──────────────────────────────────
          if (perluGanti.isNotEmpty) ...[
            _sectionHeader('⚠  PERLU DIGANTI', const Color(0xFFE53935)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _PartCard(
                  part: perluGanti[i],
                  kmSekarang: motor.kmSekarang,
                  onTandaiGanti: () => onTandaiGanti(perluGanti[i]),
                ),
                childCount: perluGanti.length,
              ),
            ),
          ],

          // ── KONDISI BAIK ─────────────────────────────────
          if (aman.isNotEmpty) ...[
            _sectionHeader('✓  KONDISI BAIK', const Color(0xFF00E676)),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) => _PartCard(
                  part: aman[i],
                  kmSekarang: motor.kmSekarang,
                  onTandaiGanti: () => onTandaiGanti(aman[i]),
                ),
                childCount: aman.length,
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),

      // ── FAB UPDATE KM ─────────────────────────────────
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showUpdateKmDialog(context),
        backgroundColor: const Color(0xFFE53935),
        elevation: 8,
        icon: const Icon(Icons.speed_rounded, color: Colors.white),
        label: const Text('UPDATE KM',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5)),
      ),
    );
  }

  Widget _buildDashboardHeader(BuildContext context, double pctSehat) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0A0A0F), Color(0xFF1A0A0A), Color(0xFF0A0A0F)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          // Decorative racing stripes
          Positioned(
            right: -30,
            top: 0,
            bottom: 0,
            child: Transform.rotate(
              angle: -0.1,
              child: Container(
                width: 6,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.15),
                ),
              ),
            ),
          ),
          Positioned(
            right: 20,
            top: 0,
            bottom: 0,
            child: Transform.rotate(
              angle: -0.1,
              child: Container(
                width: 3,
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935).withOpacity(0.08),
                ),
              ),
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 80, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Motor name & plate
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          motor.nama.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: const Color(0xFFE53935), width: 1.5),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            motor.platNomor,
                            style: const TextStyle(
                              color: Color(0xFFE53935),
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Speedometer circle
                    _buildSpeedometer(pctSehat),
                  ],
                ),

                const SizedBox(height: 14),

                // KM display
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _fmt(motor.kmSekarang),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'KM',
                      style: TextStyle(
                        color: Color(0xFFE53935),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedometer(double pctSehat) {
    final color = pctSehat > 0.7
        ? const Color(0xFF00E676)
        : pctSehat > 0.4
            ? const Color(0xFFFFD600)
            : const Color(0xFFE53935);
    return SizedBox(
      width: 80,
      height: 80,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: CircularProgressIndicator(
              value: pctSehat,
              strokeWidth: 6,
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${(pctSehat * 100).toInt()}%',
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                'SEHAT',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsBar(int perlu, int aman) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF12121A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E1E2E)),
      ),
      child: Row(
        children: [
          _statItem('${motor.parts.length}', 'TOTAL PART', Colors.white70),
          _divider(),
          _statItem('$perlu', 'PERLU GANTI', const Color(0xFFE53935)),
          _divider(),
          _statItem('$aman', 'KONDISI BAIK', const Color(0xFF00E676)),
        ],
      ),
    );
  }

  Widget _statItem(String val, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(val,
              style: TextStyle(
                  color: color, fontSize: 22, fontWeight: FontWeight.w900)),
          Text(label,
              style: const TextStyle(
                  color: Colors.white38,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
        ],
      ),
    );
  }

  Widget _divider() =>
      Container(width: 1, height: 36, color: const Color(0xFF1E1E2E));

  SliverToBoxAdapter _sectionHeader(String title, Color color) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
        child: Row(
          children: [
            Container(
                width: 3,
                height: 16,
                color: color,
                margin: const EdgeInsets.only(right: 10)),
            Text(title,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2)),
          ],
        ),
      ),
    );
  }

  Future<void> _showUpdateKmDialog(BuildContext context) async {
    final controller = TextEditingController(text: motor.kmSekarang.toString());
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF12121A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.speed_rounded, color: Color(0xFFE53935), size: 20),
                  SizedBox(width: 8),
                  Text('UPDATE ODOMETER',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.5,
                          fontSize: 14)),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900),
                decoration: InputDecoration(
                  suffixText: 'KM',
                  suffixStyle: const TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2),
                  enabledBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Color(0xFF2E2E3E))),
                  focusedBorder: const UnderlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xFFE53935), width: 2)),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white38,
                        side: const BorderSide(color: Color(0xFF2E2E3E)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('BATAL',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, letterSpacing: 1)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final val = int.tryParse(controller.text);
                        if (val != null && val >= 0) Navigator.pop(ctx, val);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE53935),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('SIMPAN',
                          style: TextStyle(
                              fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (result != null) await onUpdateKm(result);
  }
}

// ─────────────────────────────────────────────────────────
// PART CARD
// ─────────────────────────────────────────────────────────
class _PartCard extends StatelessWidget {
  final PartModel part;
  final int kmSekarang;
  final VoidCallback onTandaiGanti;

  const _PartCard({
    required this.part,
    required this.kmSekarang,
    required this.onTandaiGanti,
  });

  String _fmt(int km) => km.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    final perlu = part.perluGanti(kmSekarang);
    final persen = part.persentasePakai(kmSekarang);
    final sisa = part.sisaKm(kmSekarang);

    final Color barColor = perlu
        ? const Color(0xFFE53935)
        : persen > 0.75
            ? const Color(0xFFFFD600)
            : const Color(0xFF00E676);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFF12121A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: perlu
              ? const Color(0xFFE53935).withOpacity(0.4)
              : const Color(0xFF1E1E2E),
          width: perlu ? 1.5 : 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Row(
              children: [
                // Icon box
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: barColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: barColor.withOpacity(0.3), width: 1),
                  ),
                  child: Center(
                    child:
                        Text(part.ikon, style: const TextStyle(fontSize: 20)),
                  ),
                ),
                const SizedBox(width: 12),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        part.nama.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        perlu ? '⚠  SEGERA GANTI' : 'SISA  ${_fmt(sisa)} KM',
                        style: TextStyle(
                          color: barColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Button
                if (perlu)
                  GestureDetector(
                    onTap: () => _confirm(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'GANTI',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Progress bar + km info
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('GANTI KM ${_fmt(part.kmTerakhirGanti)}',
                        style: const TextStyle(
                            color: Colors.white24,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5)),
                    Text('INTERVAL ${_fmt(part.intervalKm)} KM',
                        style: const TextStyle(
                            color: Colors.white24,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5)),
                  ],
                ),
                const SizedBox(height: 5),
                Stack(
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: persen,
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: barColor.withOpacity(0.5),
                              blurRadius: 4,
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: const Color(0xFF12121A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(part.ikon, style: const TextStyle(fontSize: 40)),
              const SizedBox(height: 12),
              Text(
                part.nama.toUpperCase(),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 15),
              ),
              const SizedBox(height: 8),
              const Text(
                'Konfirmasi penggantian part ini?',
                style: TextStyle(color: Colors.white54, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white38,
                        side: const BorderSide(color: Color(0xFF2E2E3E)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('BATAL',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00E676),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('SUDAH GANTI',
                          style: TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (ok == true) {
      onTandaiGanti();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Color(0xFF00E676)),
              const SizedBox(width: 8),
              Text('${part.nama} berhasil diganti!',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          backgroundColor: const Color(0xFF1A2A1A),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
      }
    }
  }
}
