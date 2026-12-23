import 'package:flutter/material.dart';

import '../models/glow_models.dart';
import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import '../utils/format.dart';
import 'skin_analysis_page.dart';
import 'skin_result_page.dart';

/// Riwayat analisis kulit.
class HistoryPage extends StatefulWidget {
  final UserModel user;

  const HistoryPage({super.key, required this.user});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<AnalysisRecord> _records = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await StorageService.getHistory(widget.user.username);
    if (!mounted) return;
    setState(() {
      _records = list;
      _loading = false;
    });
  }

  Future<void> _clear() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GlowColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus riwayat?'),
        content: const Text('Semua riwayat analisis kulit akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await StorageService.clearHistory(widget.user.username);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Analisis'),
        actions: [
          if (_records.isNotEmpty)
            IconButton(
              tooltip: 'Hapus semua',
              onPressed: _clear,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: GlowColors.roseDeep),
            )
          : _records.isEmpty
              ? EmptyState(
                  icon: Icons.history,
                  title: 'Belum ada riwayat',
                  message:
                      'Hasil analisis kulitmu akan tersimpan di sini setiap kali kamu melakukan analisis.',
                  action: ElevatedButton(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SkinAnalysisPage(user: widget.user),
                        ),
                      );
                      _load();
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Mulai Analisis Kulit'),
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _records.length,
                  itemBuilder: (context, i) {
                    final r = _records[i];
                    final type = SkinData.typeInfo(r.skinType);
                    final concern = SkinData.concernInfo(r.concern);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(24),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SkinResultPage(
                              user: widget.user,
                              record: r,
                            ),
                          ),
                        ),
                        child: GlowCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor: GlowColors.mint,
                                child: Icon(type.icon, color: GlowColors.plum),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      type.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      concern.name,
                                      style: const TextStyle(
                                        color: GlowColors.plumLight,
                                        fontSize: 13,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatDate(r.date),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              if (i == 0) const TagPill('Terbaru'),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
