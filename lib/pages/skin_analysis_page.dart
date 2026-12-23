import 'package:flutter/material.dart';

import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import 'skin_result_page.dart';

/// Kuis analisis kulit: menentukan tipe kulit dan keluhan utama.
class SkinAnalysisPage extends StatefulWidget {
  final UserModel user;

  const SkinAnalysisPage({super.key, required this.user});

  @override
  State<SkinAnalysisPage> createState() => _SkinAnalysisPageState();
}

class _SkinAnalysisPageState extends State<SkinAnalysisPage> {
  int _index = 0;
  final List<int?> _answers =
      List<int?>.filled(SkinData.questions.length, null);
  bool _saving = false;

  Future<void> _next() async {
    if (_index < SkinData.questions.length - 1) {
      setState(() => _index++);
      return;
    }

    setState(() => _saving = true);
    final outcome = SkinData.analyze(_answers.map((a) => a ?? 0).toList());
    await StorageService.addAnalysis(widget.user.username, outcome.record);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SkinResultPage(
          user: widget.user,
          record: outcome.record,
          scores: outcome.typeScores,
        ),
      ),
    );
  }

  Widget _optionTile(int i) {
    final option = SkinData.questions[_index].options[i];
    final selected = _answers[_index] == i;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => setState(() => _answers[_index] = i),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? GlowColors.roseSoft : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? GlowColors.roseDeep : GlowColors.yellow,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? GlowColors.roseDeep : GlowColors.plumLight,
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(option.text)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = SkinData.questions.length;
    final question = SkinData.questions[_index];
    final isLast = _index == total - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Analisis Kulit')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Text(
                    'Pertanyaan ${_index + 1} dari $total',
                    style: const TextStyle(color: GlowColors.plumLight),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: (_index + 1) / total,
                  minHeight: 8,
                  backgroundColor: GlowColors.yellow,
                  color: GlowColors.roseDeep,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        question.question,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: GlowColors.plum,
                        ),
                      ),
                      if (question.hint.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          question.hint,
                          style: const TextStyle(color: GlowColors.plumLight),
                        ),
                      ],
                      const SizedBox(height: 18),
                      for (var i = 0; i < question.options.length; i++)
                        _optionTile(i),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (_index > 0) ...[
                    Expanded(
                      child: SizedBox(
                        height: 50,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: GlowColors.plum,
                            side: const BorderSide(color: GlowColors.roseDeep),
                            shape: const StadiumBorder(),
                          ),
                          onPressed:
                              _saving ? null : () => setState(() => _index--),
                          child: const Text('Kembali'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed:
                            (_answers[_index] == null || _saving) ? null : _next,
                        child: _saving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(isLast ? 'Lihat Hasil' : 'Lanjut'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
