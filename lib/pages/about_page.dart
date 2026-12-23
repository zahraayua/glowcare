import 'package:flutter/material.dart';

import '../theme/glow_theme.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _features = [
    'Analisis kulit: kuis untuk mengenali tipe kulit dan keluhan utama',
    'Chat konsultasi dengan asisten Glowie',
    'Booking jadwal konsultasi dengan dokter',
    'Rutinitas perawatan pagi & malam dengan checklist harian',
    'Rekomendasi skincare personal sesuai tipe kulit dan keluhan',
    'Tips perawatan dan kamus bahan aktif',
    'Riwayat analisis kulit',
  ];

  Widget _infoTile(IconData icon, String title, String value, Color color) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color,
        child: Icon(icon, color: GlowColors.plum),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: GlowColors.plumLight),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informasi Aplikasi')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            GlowHeader(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: glowShadow,
                    ),
                    child: const Icon(
                      Icons.spa,
                      size: 54,
                      color: GlowColors.roseDeep,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'GlowCare',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Text('Konsultasi Perawatan Wajah'),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GlowCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _infoTile(
                          Icons.description_outlined,
                          'Deskripsi',
                          'Aplikasi mobile berbasis Flutter untuk konsultasi perawatan wajah: mengenali tipe kulit, '
                              'mendapat rutinitas skincare yang sesuai, berkonsultasi, dan membuat janji dengan dokter secara online, '
                              'tanpa harus datang langsung ke klinik.',
                          GlowColors.mint,
                        ),
                        const Divider(height: 0),
                        _infoTile(Icons.numbers, 'Versi', '1.0.0',
                            GlowColors.sky),
                        const Divider(height: 0),
                        _infoTile(Icons.code, 'Pengembang',
                            'Zahra Ayu Adinda - 24.0504.0022',
                            GlowColors.peach),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Fitur Utama', icon: Icons.star),
                        const SizedBox(height: 10),
                        for (final f in _features)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle,
                                    size: 18, color: GlowColors.roseDeep),
                                const SizedBox(width: 8),
                                Expanded(child: Text(f)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'GlowCare memberi informasi edukatif dan bukan pengganti pemeriksaan atau diagnosis dokter.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: GlowColors.plumLight,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Kembali ke Dashboard'),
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
}
