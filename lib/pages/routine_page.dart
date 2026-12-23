import 'package:flutter/material.dart';

import '../models/glow_models.dart';
import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import '../utils/format.dart';
import 'skin_analysis_page.dart';

/// Rutinitas perawatan pagi & malam beserta checklist harian.
class RoutinePage extends StatefulWidget {
  final UserModel user;

  const RoutinePage({super.key, required this.user});

  @override
  State<RoutinePage> createState() => _RoutinePageState();
}

class _RoutinePageState extends State<RoutinePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tab = TabController(length: 2, vsync: this);
  final String _today = dateKey(DateTime.now());

  AnalysisRecord? _record;
  Set<String> _done = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final record = await StorageService.getLatestAnalysis(widget.user.username);
    final done =
        await StorageService.getRoutineDone(widget.user.username, _today);
    if (!mounted) return;
    setState(() {
      _record = record;
      _done = done;
      _loading = false;
    });
  }

  Future<void> _toggle(String id, bool value) async {
    setState(() {
      if (value) {
        _done.add(id);
      } else {
        _done.remove(id);
      }
    });
    await StorageService.setRoutineDone(widget.user.username, _today, _done);
  }

  Widget _stepCard(String period, int index, RoutineStep step) {
    final id = '${period}_$index';
    final checked = _done.contains(id);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: glowShadow,
      ),
      child: CheckboxListTile(
        value: checked,
        onChanged: (v) => _toggle(id, v ?? false),
        activeColor: GlowColors.roseDeep,
        controlAffinity: ListTileControlAffinity.trailing,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        title: Text(
          '${index + 1}. ${step.title}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: checked ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            step.detail,
            style: const TextStyle(color: GlowColors.plumLight, fontSize: 13),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rutinitas Perawatan')),
        body: const Center(
          child: CircularProgressIndicator(color: GlowColors.roseDeep),
        ),
      );
    }

    final record = _record;
    if (record == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Rutinitas Perawatan')),
        body: EmptyState(
          icon: Icons.face_retouching_natural,
          title: 'Belum ada rutinitas',
          message:
              'Lakukan analisis kulit dulu agar rutinitas disesuaikan dengan tipe kulit dan keluhanmu.',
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

    final routine = SkinData.routine(record.skinType, record.concern);
    final pagi = routine['pagi']!;
    final malam = routine['malam']!;
    final total = pagi.length + malam.length;
    final doneCount = _done.length > total ? total : _done.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rutinitas Perawatan'),
        bottom: TabBar(
          controller: _tab,
          labelColor: GlowColors.plum,
          indicatorColor: GlowColors.roseDeep,
          tabs: const [
            Tab(icon: Icon(Icons.wb_sunny_outlined), text: 'Pagi'),
            Tab(icon: Icon(Icons.nightlight_outlined), text: 'Malam'),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: GlowCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${SkinData.typeInfo(record.skinType).name} · ${SkinData.concernInfo(record.concern).name}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Hari ini: $doneCount dari $total langkah selesai',
                    style: const TextStyle(
                      color: GlowColors.plumLight,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : doneCount / total,
                      minHeight: 10,
                      backgroundColor: GlowColors.yellow,
                      color: GlowColors.roseDeep,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (var i = 0; i < pagi.length; i++)
                      _stepCard('pagi', i, pagi[i]),
                  ],
                ),
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (var i = 0; i < malam.length; i++)
                      _stepCard('malam', i, malam[i]),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
