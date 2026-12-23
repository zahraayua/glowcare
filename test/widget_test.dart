import 'package:flutter_test/flutter_test.dart';

import 'package:uts_zahra/models/skin_data.dart';
import 'package:uts_zahra/services/glow_bot.dart';
import 'package:uts_zahra/utils/format.dart';

void main() {
  test('formatRupiah memakai pemisah ribuan', () {
    expect(formatRupiah(1250000), 'Rp 1.250.000');
    expect(formatRupiah(500), 'Rp 500');
  });

  test('analisis: jawaban kulit berminyak berjerawat', () {
    // Q1 berminyak, Q2 berminyak, Q3 berminyak, Q4 jerawat sering,
    // Q5 aman, Q6 jerawat, Q7 setiap hari.
    final outcome = SkinData.analyze([2, 0, 0, 0, 2, 0, 0]);
    expect(outcome.record.skinType, 'berminyak');
    expect(outcome.record.concern, 'jerawat');
  });

  test('bot menjawab topik jerawat dan kondisi darurat', () {
    expect(GlowBot.reply('kulitku jerawatan'), contains('jerawat'));
    expect(GlowBot.reply('wajahku bengkak dan bernanah'), contains('dokter'));
  });
}
