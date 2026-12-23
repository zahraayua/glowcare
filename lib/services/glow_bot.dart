/// Asisten konsultasi sederhana berbasis kata kunci (tanpa AI eksternal).
/// Jawaban bersifat edukatif, bukan diagnosis medis.
class _Rule {
  final List<String> keywords;
  final String answer;

  const _Rule(this.keywords, this.answer);
}

class GlowBot {
  static const quickTopics = [
    'Jerawat',
    'Komedo',
    'Kulit kusam',
    'Flek hitam',
    'Kulit berminyak',
    'Kulit kering',
    'Kulit sensitif',
    'Sunscreen',
    'Anti-aging',
    'Urutan skincare',
    'Pori besar',
    'Mata panda',
  ];

  static const _urgent = _Rule(
    ['bengkak', 'bernanah', 'demam', 'sesak', 'darah', 'melepuh', 'alergi parah'],
    'Gejala yang kamu sebut bisa jadi tanda kondisi yang perlu diperiksa langsung.\n\n'
        '• Segera konsultasi ke dokter kulit atau fasilitas kesehatan terdekat.\n'
        '• Bila disertai sesak napas atau bengkak di wajah/bibir, segera ke IGD.\n'
        '• Hentikan sementara produk baru yang dipakai.\n\n'
        'Kamu juga bisa memakai menu Booking Dokter di aplikasi ini.',
  );

  static const _rules = <_Rule>[
    _Rule(
      ['terima kasih', 'makasih', 'thanks'],
      'Sama-sama! Kalau ada keluhan kulit lain, tanya saja ya. Jangan lupa sunscreen hari ini.',
    ),
    _Rule(
      ['flek', 'hiperpigmentasi', 'bekas jerawat', 'noda hitam', 'melasma'],
      'Untuk flek dan bekas jerawat:\n\n'
          '• Pagi: serum vitamin C, lalu sunscreen SPF 30+ yang disiplin (ini paling penting).\n'
          '• Malam: azelaic acid atau alpha arbutin.\n'
          '• Hasil biasanya terlihat setelah 8-12 minggu pemakaian konsisten.\n'
          '• Hindari mencungkil atau menggosok area flek.\n\n'
          'Flek yang cepat membesar, berubah bentuk, atau berdarah perlu diperiksa dokter.',
    ),
    _Rule(
      ['komedo', 'blackhead', 'whitehead'],
      'Komedo terjadi saat pori tersumbat minyak dan sel kulit mati.\n\n'
          '• Gunakan BHA (salicylic acid) 2-3 kali seminggu.\n'
          '• Cuci muka 2 kali sehari dengan pembersih lembut.\n'
          '• Clay mask 1 kali seminggu di area hidung dan dagu.\n'
          '• Jangan dipencet karena bisa meradang dan meninggalkan bekas.',
    ),
    _Rule(
      ['jerawat', 'acne', 'breakout', 'bruntusan'],
      'Untuk jerawat, ini langkah awal yang aman:\n\n'
          '• Cuci muka 2 kali sehari dengan pembersih lembut.\n'
          '• Gunakan niacinamide di pagi hari dan BHA (salicylic acid) 2-3 malam per minggu.\n'
          '• Tetap pakai pelembap ringan dan sunscreen.\n'
          '• Jangan dipencet, dan ganti sarung bantal rutin.\n\n'
          'Bila jerawat meradang, bernanah, atau tidak membaik setelah 6-8 minggu, sebaiknya periksa ke dokter kulit.',
    ),
    _Rule(
      ['kusam', 'tidak cerah', 'glowing', 'belang'],
      'Kulit kusam biasanya karena sel kulit mati menumpuk dan kurang hidrasi.\n\n'
          '• Pagi: serum vitamin C dan sunscreen.\n'
          '• Malam: AHA ringan (lactic atau mandelic acid) 1-2 kali seminggu.\n'
          '• Cukupi air putih dan tidur.\n'
          '• Jangan scrub kasar karena bisa merusak skin barrier.',
    ),
    _Rule(
      ['berminyak', 'mengkilap', 'mengilap'],
      'Untuk kulit berminyak:\n\n'
          '• Gunakan gel cleanser 2 kali sehari (jangan lebih dari 3 kali).\n'
          '• Tetap pakai pelembap gel yang oil-free.\n'
          '• Niacinamide membantu mengontrol minyak.\n'
          '• Pilih sunscreen bertekstur gel atau matte.',
    ),
    _Rule(
      ['kering', 'mengelupas', 'kencang', 'dehidrasi'],
      'Untuk kulit kering atau dehidrasi:\n\n'
          '• Gunakan cleanser krim yang lembut, hindari air panas.\n'
          '• Serum hyaluronic acid pada kulit yang masih lembap.\n'
          '• Pelembap dengan ceramide dan squalane, lebih tebal di malam hari.\n'
          '• Hindari scrub dan bahan aktif keras sampai kulit pulih.',
    ),
    _Rule(
      ['sensitif', 'perih', 'kemerahan', 'merah', 'gatal', 'iritasi'],
      'Kulit sensitif atau iritasi perlu penanganan lembut:\n\n'
          '• Hentikan sementara bahan aktif (retinol, AHA, BHA, scrub).\n'
          '• Pakai pembersih fragrance-free dan krim barrier dengan ceramide atau centella.\n'
          '• Lakukan patch test sebelum memakai produk baru.\n'
          '• Gunakan mineral sunscreen.\n\n'
          'Bila kemerahan menetap lebih dari beberapa hari atau makin parah, konsultasikan ke dokter.',
    ),
    _Rule(
      ['sunscreen', 'tabir surya', 'spf', 'sunblock'],
      'Sunscreen adalah langkah terpenting perawatan wajah.\n\n'
          '• Pilih SPF 30 atau lebih dengan label broad spectrum.\n'
          '• Oleskan sekitar dua ruas jari untuk wajah dan leher.\n'
          '• Ulangi tiap 2-3 jam bila di luar ruangan atau berkeringat.\n'
          '• Tetap dipakai saat mendung atau di dalam ruangan dekat jendela.',
    ),
    _Rule(
      ['keriput', 'garis halus', 'kerutan', 'anti-aging', 'anti aging', 'penuaan', 'retinol'],
      'Untuk garis halus dan pencegahan penuaan:\n\n'
          '• Pagi: antioksidan (vitamin C) dan sunscreen setiap hari.\n'
          '• Malam: retinol konsentrasi rendah, mulai 2 kali seminggu.\n'
          '• Pelembap yang baik menjaga kulit tetap kenyal.\n'
          '• Retinol tidak dianjurkan untuk ibu hamil atau menyusui.',
    ),
    _Rule(
      ['pori'],
      'Ukuran pori sebagian besar ditentukan genetik, tapi tampilannya bisa dirapikan:\n\n'
          '• Bersihkan wajah rutin dan gunakan BHA 2-3 kali seminggu.\n'
          '• Niacinamide membantu menyamarkan tampilan pori.\n'
          '• Gunakan sunscreen karena kerusakan UV membuat pori tampak lebih besar.',
    ),
    _Rule(
      ['mata panda', 'kantung mata', 'panda'],
      'Mata panda bisa karena genetik, kurang tidur, atau pigmentasi.\n\n'
          '• Tidur cukup 7-8 jam dan kurangi begadang.\n'
          '• Gunakan eye cream dengan vitamin C atau kafein pada pagi hari.\n'
          '• Kompres dingin dapat membantu mengurangi kantung mata.\n'
          '• Sunscreen di area sekitar mata tetap penting.',
    ),
    _Rule(
      ['dokter', 'booking', 'jadwal', 'janji'],
      'Kamu bisa membuat janji dengan dokter lewat menu Booking Dokter di Dashboard: '
          'pilih dokter, mode konsultasi (chat atau video call), tanggal, dan jam yang tersedia.',
    ),
    _Rule(
      ['produk', 'rekomendasi', 'merek'],
      'Buka menu Rekomendasi Skincare di Dashboard untuk melihat paket produk yang cocok dengan tipe kulit dan keluhanmu: '
          'jenis produk, kandungan yang dicari, dan cara pemakaiannya.',
    ),
  ];

  static const _greetingWords = ['halo', 'hai', 'hi', 'hallo', 'hello', 'pagi', 'siang', 'sore', 'malam'];

  static String reply(String input, {String? skinTypeName}) {
    final text = input.toLowerCase().trim();
    if (text.isEmpty) return 'Ceritakan keluhan kulitmu ya, nanti aku bantu.';

    // Kondisi darurat diprioritaskan.
    if (_urgent.keywords.any(text.contains)) return _urgent.answer;

    // Rutinitas dijawab terpisah supaya bisa dipersonalisasi.
    if (['urutan', 'rutinitas', 'routine', 'langkah'].any(text.contains)) {
      final personal = skinTypeName == null
          ? 'Kamu belum melakukan analisis kulit. Coba menu Analisis Kulit agar rutinitasnya sesuai tipe kulitmu.'
          : 'Dari analisis terakhir, tipe kulitmu: $skinTypeName. Lihat menu Rutinitas untuk langkah lengkapnya.';
      return 'Urutan dasar skincare:\n\n'
          '• Pagi: cleanser, serum, pelembap, sunscreen.\n'
          '• Malam: pembersih minyak (bila pakai sunscreen/make up), cleanser, serum atau treatment, pelembap.\n\n'
          '$personal';
    }

    for (final rule in _rules) {
      if (rule.keywords.any(text.contains)) return rule.answer;
    }

    final words = text.split(RegExp(r'[^a-z]+')).where((w) => w.isNotEmpty);
    if (words.length <= 4 && words.any(_greetingWords.contains)) {
      return 'Halo! Aku Glowie. Ceritakan keluhan kulitmu atau pilih topik di bawah, misalnya jerawat, kulit kusam, atau sunscreen.';
    }

    return 'Maaf, aku belum paham keluhannya. Coba tulis dengan kata kunci seperti jerawat, komedo, kusam, flek, '
        'berminyak, kering, sensitif, atau sunscreen. Untuk kasus yang berat, sebaiknya buat janji dengan dokter lewat menu Booking Dokter.';
  }
}
