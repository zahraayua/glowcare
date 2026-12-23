import 'package:flutter/material.dart';

import '../models/glow_models.dart';
import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../theme/glow_theme.dart';
import '../utils/format.dart';
import 'booking_page.dart';
import 'recommendation_page.dart';
import 'routine_page.dart';

/// Hasil analisis kulit: tipe kulit, keluhan, saran, dan bahan yang cocok.
class SkinResultPage extends StatelessWidget {
  final UserModel user;
  final AnalysisRecord record;

  /// Skor tiap tipe kulit (hanya ada tepat setelah kuis, tidak dari riwayat).
  final Map<String, int>? scores;

  const SkinResultPage({
    super.key,
    required this.user,
    required this.record,
    this.scores,
  });

  Widget _bullets(List<String> items, IconData icon, Color color) {
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 8),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _scoreBars() {
    final s = scores!;
    final total = s.values.fold<int>(0, (a, b) => a + b);
    return GlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Kecocokan Tipe Kulit', icon: Icons.insights),
          const SizedBox(height: 12),
          for (final key in SkinData.typeOrder)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    child: Text(
                      SkinData.typeInfo(key).name.replaceFirst('Kulit ', ''),
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : (s[key] ?? 0) / total,
                        minHeight: 10,
                        backgroundColor: GlowColors.yellow,
                        color: key == record.skinType
                            ? GlowColors.roseDeep
                            : GlowColors.rose,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    child: Text(
                      total == 0
                          ? '0%'
                          : '${(((s[key] ?? 0) * 100) / total).round()}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final type = SkinData.typeInfo(record.skinType);
    final concern = SkinData.concernInfo(record.concern);

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Analisis')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            GlowHeader(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white,
                    child: Icon(type.icon, size: 42, color: GlowColors.roseDeep),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tipe kulitmu',
                    style: TextStyle(color: GlowColors.plum),
                  ),
                  Text(
                    type.name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: GlowColors.plum,
                    ),
                  ),
                  Text(
                    'Dianalisis pada ${formatDate(record.date)}',
                    style: const TextStyle(color: GlowColors.plumLight),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GlowCard(child: Text(type.summary)),
                  const SizedBox(height: 16),
                  if (scores != null) ...[
                    _scoreBars(),
                    const SizedBox(height: 16),
                  ],
                  GlowCard(
                    color: GlowColors.lavender,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(concern.icon, color: GlowColors.plum),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Keluhan utama: ${concern.name}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: GlowColors.plum,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(concern.summary),
                        if (concern.warning.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            concern.warning,
                            style: const TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Yang sebaiknya dilakukan',
                            icon: Icons.check_circle_outline),
                        const SizedBox(height: 10),
                        _bullets(type.dos, Icons.check_circle,
                            const Color(0xFF66BB6A)),
                        const SizedBox(height: 8),
                        const SectionTitle('Yang sebaiknya dihindari',
                            icon: Icons.highlight_off),
                        const SizedBox(height: 10),
                        _bullets(type.donts, Icons.cancel, GlowColors.error),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Bahan yang cocok',
                            icon: Icons.science_outlined),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final g in type.goodIngredients) TagPill(g),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const SectionTitle('Bahan yang perlu dihindari',
                            icon: Icons.block),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final a in type.avoidIngredients)
                              TagPill(a, color: GlowColors.peach),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Hasil ini merupakan panduan awal berdasarkan jawabanmu dan bukan diagnosis medis.',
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
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecommendationPage(user: user),
                        ),
                      ),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Lihat Rekomendasi Skincare'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GlowColors.plum,
                        side: const BorderSide(color: GlowColors.roseDeep),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RoutinePage(user: user),
                        ),
                      ),
                      icon: const Icon(Icons.checklist),
                      label: const Text('Lihat Rutinitas Perawatan'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: GlowColors.plum,
                        side: const BorderSide(color: GlowColors.roseDeep),
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BookingPage(user: user),
                        ),
                      ),
                      icon: const Icon(Icons.event_available_outlined),
                      label: const Text('Konsultasi dengan Dokter'),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Kembali'),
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
