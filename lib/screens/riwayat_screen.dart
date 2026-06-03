// lib/screens/riwayat_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/part_model.dart';

class RiwayatScreen extends StatelessWidget {
  final List<PartModel> parts;
  const RiwayatScreen({super.key, required this.parts});

  String _fmt(int km) => km.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');

  @override
  Widget build(BuildContext context) {
    final semua = <Map<String, dynamic>>[];
    for (final part in parts) {
      for (final r in part.riwayat) {
        semua.add({'part': part, 'r': r});
      }
    }
    semua.sort((a, b) => (b['r'] as RiwayatGanti)
        .tanggal
        .compareTo((a['r'] as RiwayatGanti).tanggal));

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFF0A0A0F),
            automaticallyImplyLeading: false,
            title: const Row(
              children: [
                Icon(Icons.history_rounded, color: Color(0xFFE53935), size: 20),
                SizedBox(width: 10),
                Text('RIWAYAT',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                      fontSize: 18,
                    )),
                Text(' SERVIS',
                    style: TextStyle(
                      color: Color(0xFFE53935),
                      fontWeight: FontWeight.w300,
                      letterSpacing: 3,
                      fontSize: 18,
                    )),
              ],
            ),
          ),

          if (semua.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF12121A),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFF1E1E2E)),
                      ),
                      child: const Icon(Icons.history_rounded,
                          color: Colors.white24, size: 40),
                    ),
                    const SizedBox(height: 16),
                    const Text('BELUM ADA RIWAYAT',
                        style: TextStyle(
                            color: Colors.white38,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                            fontSize: 13)),
                    const SizedBox(height: 6),
                    const Text('Catat penggantian part dari Dashboard',
                        style: TextStyle(color: Colors.white24, fontSize: 12)),
                  ],
                ),
              ),
            )
          else ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF12121A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF1E1E2E)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.build_circle_outlined,
                          color: Color(0xFFE53935), size: 16),
                      const SizedBox(width: 8),
                      Text(
                        '${semua.length} CATATAN PENGGANTIAN',
                        style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final part = semua[i]['part'] as PartModel;
                  final r = semua[i]['r'] as RiwayatGanti;
                  return _RiwayatCard(part: part, r: r, fmtKm: _fmt);
                },
                childCount: semua.length,
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

class _RiwayatCard extends StatelessWidget {
  final PartModel part;
  final RiwayatGanti r;
  final String Function(int) fmtKm;

  const _RiwayatCard({
    required this.part,
    required this.r,
    required this.fmtKm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF12121A),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1E1E2E)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border:
                  Border.all(color: const Color(0xFFE53935).withOpacity(0.3)),
            ),
            child: Center(
                child: Text(part.ikon, style: const TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  part.nama.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.speed_rounded,
                        color: Colors.white38, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${fmtKm(r.kmSaatGanti)} KM',
                      style: const TextStyle(
                          color: Color(0xFFE53935),
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                if (r.catatan != null && r.catatan!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(r.catatan!,
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 11)),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DateFormat('dd MMM').format(r.tanggal),
                style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    fontWeight: FontWeight.w700),
              ),
              Text(
                DateFormat('yyyy').format(r.tanggal),
                style: const TextStyle(color: Colors.white24, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
