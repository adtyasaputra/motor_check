// lib/widgets/part_card.dart

import 'package:flutter/material.dart';
import '../models/part_model.dart';

class PartCard extends StatelessWidget {
  final PartModel part;
  final int kmSekarang;
  final VoidCallback onTandaiGanti;

  const PartCard({
    super.key,
    required this.part,
    required this.kmSekarang,
    required this.onTandaiGanti,
  });

  @override
  Widget build(BuildContext context) {
    final perlu = part.perluGanti(kmSekarang);
    final persen = part.persentasePakai(kmSekarang);
    final sisa = part.sisaKm(kmSekarang);

    final Color statusColor = perlu
        ? Colors.orange
        : persen > 0.75
            ? Colors.yellow
            : Colors.greenAccent;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D27),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: perlu
              ? Colors.orange.withOpacity(0.5)
              : Colors.white.withOpacity(0.05),
          width: perlu ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                // Ikon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child:
                        Text(part.ikon, style: const TextStyle(fontSize: 22)),
                  ),
                ),
                const SizedBox(width: 12),

                // Nama & info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        part.nama,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        perlu
                            ? '⚠️ Segera ganti!'
                            : 'Sisa: ${_formatKm(sisa)} km',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight:
                              perlu ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),

                // Tombol ganti
                if (perlu)
                  TextButton(
                    onPressed: _konfirmasiGanti(context),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.orange.withOpacity(0.15),
                      foregroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    child: const Text('Sudah\nGanti',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 11)),
                  ),
              ],
            ),

            const SizedBox(height: 12),

            // Progress bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Terakhir ganti: ${_formatKm(part.kmTerakhirGanti)} km',
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                    Text(
                      'Interval: ${_formatKm(part.intervalKm)} km',
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: persen,
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  VoidCallback _konfirmasiGanti(BuildContext context) {
    return () async {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF1A1D27),
          title: Text(
            'Tandai ${part.nama} Sudah Diganti?',
            style: const TextStyle(color: Colors.white),
          ),
          content: Text(
            'Ini akan mencatat bahwa ${part.nama} telah diganti pada ${_formatKm(kmSekarang)} km.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Ya, Sudah Diganti'),
            ),
          ],
        ),
      );
      if (confirm == true) onTandaiGanti();
    };
  }

  String _formatKm(int km) {
    return km.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
  }
}
