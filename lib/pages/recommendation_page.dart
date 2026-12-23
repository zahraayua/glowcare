import 'package:flutter/material.dart';

import '../models/glow_models.dart';
import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import '../utils/format.dart';
import 'booking_page.dart';
import 'routine_page.dart';
import 'skin_analysis_page.dart';

/// Rekomendasi skincare personal setelah analisis / konsultasi.
class RecommendationPage extends StatefulWidget {
  final UserModel user;

  const RecommendationPage({super.key, required this.user});

  @override
  State<RecommendationPage> createState() => _RecommendationPageState();
}

class _RecommendationPageState extends State<RecommendationPage> {
  AnalysisRecord? _record;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final record = await StorageService.getLatestAnalysis(widget.user.username);
    if (!mounted) return;
    setState(() {
      _record = record;
      _loading = false;
    });
  }

  void _go(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Widget _itemCard(int no, SkincareItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: GlowCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: GlowColors.mint,
                  child: Icon(item.icon, color: GlowColors.plum),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$no. ${item.category}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: GlowColors.plumLight,
                        ),
                      ),
                      Text(
                        item.productType,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(item.howToChoose, style: const TextStyle(fontSize: 13)),
            if (item.ingredients.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Text(
                'Cari kandungan:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final i in item.ingredients) TagPill(i)],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.schedule, size: 16, color: GlowColors.roseDeep),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    item.when,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appBar = AppBar(title: const Text('Rekomendasi Skincare'));

    if (_loading) {
      return Scaffold(
        appBar: appBar,
        body: const Center(
          child: CircularProgressIndicator(color: GlowColors.roseDeep),
        ),
      );
    }

    final record = _record;
    if (record == null) {
      return Scaffold(
        appBar: appBar,
        body: EmptyState(
          icon: Icons.auto_awesome,
          title: 'Belum ada rekomendasi',
          message:
              'Lakukan analisis kulit dulu supaya rekomendasi skincare sesuai dengan tipe kulit dan keluhanmu.',
          action: ElevatedButton(
            onPressed: () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => SkinAnalysisPage(user: widget.user),
              ),
            ),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text('Mulai Analisis Kulit'),
            ),
          ),
        ),
      );
    }

    final type = SkinData.typeInfo(record.skinType);
    final concern = SkinData.concernInfo(record.concern);
    final items = SkinData.recommendations(record.skinType, record.concern);
    final evalWeeks = record.concern == 'flek' ? '8-12' : '4-8';

    return Scaffold(
      appBar: appBar,
      body: SingleChildScrollView(
        child: Column(
          children: [
            GlowHeader(
              child: Column(
                children: [
                  const Icon(Icons.auto_awesome,
                      size: 34, color: GlowColors.plum),
                  const SizedBox(height: 8),
                  const Text(
                    'Paket skincare untukmu',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      TagPill(type.name, color: Colors.white),
                      TagPill(concern.name, color: Colors.white),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Berdasarkan analisis ${formatDate(record.date)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: GlowColors.plumLight,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (concern.warning.isNotEmpty) ...[
                    GlowCard(
                      color: GlowColors.lavender,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.info_outline,
                              color: GlowColors.plum),
                          const SizedBox(width: 10),
                          Expanded(child: Text(concern.warning)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SectionTitle('Produk yang dianjurkan',
                      icon: Icons.shopping_bag_outlined),
                  const SizedBox(height: 12),
                  for (var i = 0; i < items.length; i++)
                    _itemCard(i + 1, items[i]),
                  GlowCard(
                    color: GlowColors.yellow,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SectionTitle('Jika budget terbatas',
                            icon: Icons.savings_outlined),
                        SizedBox(height: 8),
                        Text(
                          'Utamakan urutan ini: 1) sunscreen, 2) pelembap, 3) pembersih wajah, 4) serum atau treatment.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  GlowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Hindari kandungan ini',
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
                  const SizedBox(height: 14),
                  GlowCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle('Tips memakai produk baru',
                            icon: Icons.tips_and_updates_outlined),
                        const SizedBox(height: 8),
                        const Text(
                          '• Lakukan patch test sebelum memakai produk baru di wajah.\n'
                          '• Perkenalkan satu produk baru setiap 1-2 minggu agar mudah mengenali penyebab reaksi.\n'
                          '• Bahan aktif (retinol, asam) dimulai 2 kali seminggu, lalu naikkan bertahap.',
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Beri waktu sekitar $evalWeeks minggu sebelum menilai hasilnya.',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Rekomendasi ini berupa jenis produk dan kandungan, bukan merek tertentu, dan bukan pengganti resep atau diagnosis dokter.',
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
                      onPressed: () => _go(RoutinePage(user: widget.user)),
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
                      onPressed: () => _go(BookingPage(user: widget.user)),
                      icon: const Icon(Icons.event_available_outlined),
                      label: const Text('Konsultasi dengan Dokter'),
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
