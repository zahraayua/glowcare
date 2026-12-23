import 'package:flutter/material.dart';

import 'glow_models.dart';

// ============================================================
// Data statis GlowCare: kuis analisis kulit, tipe kulit, keluhan,
// rutinitas, dokter, tips, dan kamus bahan aktif.
// ============================================================

class SkinOption {
  final String text;
  final Map<String, int> type; // tambahan skor tipe kulit
  final Map<String, int> concern; // tambahan skor keluhan

  const SkinOption(
    this.text, {
    this.type = const {},
    this.concern = const {},
  });
}

class SkinQuestion {
  final String question;
  final String hint;
  final List<SkinOption> options;

  const SkinQuestion(this.question, this.options, {this.hint = ''});
}

class RoutineStep {
  final String title;
  final String detail;

  const RoutineStep(this.title, this.detail);
}

class SkinTypeInfo {
  final String name;
  final IconData icon;
  final String summary;
  final List<String> dos;
  final List<String> donts;
  final List<String> goodIngredients;
  final List<String> avoidIngredients;
  final RoutineStep cleanser;
  final RoutineStep moisturizer;
  final RoutineStep sunscreen;

  const SkinTypeInfo({
    required this.name,
    required this.icon,
    required this.summary,
    required this.dos,
    required this.donts,
    required this.goodIngredients,
    required this.avoidIngredients,
    required this.cleanser,
    required this.moisturizer,
    required this.sunscreen,
  });
}

class ConcernInfo {
  final String name;
  final IconData icon;
  final String summary;
  final RoutineStep morning;
  final RoutineStep night;
  final String warning;

  const ConcernInfo({
    required this.name,
    required this.icon,
    required this.summary,
    required this.morning,
    required this.night,
    this.warning = '',
  });
}

class Doctor {
  final String name;
  final String specialty;
  final String experience;
  final double rating;
  final int fee;

  const Doctor(this.name, this.specialty, this.experience, this.rating, this.fee);
}

class TipArticle {
  final String title;
  final String body;

  const TipArticle(this.title, this.body);
}

class Ingredient {
  final String name;
  final String category;
  final String benefit;
  final String usage;
  final String caution;

  const Ingredient(
    this.name,
    this.category,
    this.benefit,
    this.usage,
    this.caution,
  );
}

class SkincareItem {
  final String category;
  final IconData icon;
  final String productType;
  final String howToChoose;
  final List<String> ingredients;
  final String when;

  const SkincareItem({
    required this.category,
    required this.icon,
    required this.productType,
    required this.howToChoose,
    required this.ingredients,
    required this.when,
  });
}

class AnalysisOutcome {
  final AnalysisRecord record;
  final Map<String, int> typeScores;

  const AnalysisOutcome(this.record, this.typeScores);
}

class SkinData {
  // Urutan ini dipakai saat skor seri (yang lebih awal menang).
  static const typeOrder = [
    'berminyak',
    'kombinasi',
    'kering',
    'sensitif',
    'normal',
  ];
  static const concernOrder = [
    'jerawat',
    'flek',
    'penuaan',
    'dehidrasi',
    'kusam',
  ];

  // ------------------------------------------------------------
  // Kuis analisis kulit
  // ------------------------------------------------------------
  static const List<SkinQuestion> questions = [
    SkinQuestion(
      'Setelah mencuci muka dan menunggu 30 menit tanpa memakai produk apa pun, kulitmu terasa...',
      [
        SkinOption('Kencang, tertarik, atau kasar',
            type: {'kering': 3}, concern: {'dehidrasi': 1}),
        SkinOption('Nyaman, tidak berminyak dan tidak kering',
            type: {'normal': 3}),
        SkinOption('Berminyak dan mengilap di seluruh wajah',
            type: {'berminyak': 3}),
        SkinOption(
            'Berminyak di dahi, hidung, dan dagu, tetapi pipi normal atau kering',
            type: {'kombinasi': 3}),
        SkinOption('Perih, merah, atau gatal', type: {'sensitif': 3}),
      ],
      hint: 'Ini cara paling mudah untuk mengenali tipe kulit.',
    ),
    SkinQuestion(
      'Menjelang siang hari, bagaimana tampilan wajahmu?',
      [
        SkinOption('Sangat mengilap di seluruh wajah', type: {'berminyak': 2}),
        SkinOption('Mengilap hanya di area dahi dan hidung (zona T)',
            type: {'kombinasi': 2}),
        SkinOption('Tetap matte, bahkan terasa kering', type: {'kering': 2}),
        SkinOption('Tampak segar dan natural', type: {'normal': 2}),
      ],
    ),
    SkinQuestion(
      'Bagaimana kondisi pori-pori wajahmu?',
      [
        SkinOption('Besar dan terlihat jelas di banyak area',
            type: {'berminyak': 2}, concern: {'jerawat': 1}),
        SkinOption('Terlihat jelas hanya di hidung dan dagu',
            type: {'kombinasi': 2}),
        SkinOption('Hampir tidak terlihat', type: {'kering': 1, 'normal': 1}),
        SkinOption('Halus dan tidak mengganggu', type: {'normal': 2}),
      ],
    ),
    SkinQuestion(
      'Seberapa sering jerawat atau komedo muncul?',
      [
        SkinOption('Hampir selalu ada, sebagian meradang',
            type: {'berminyak': 1}, concern: {'jerawat': 3}),
        SkinOption('Kadang muncul, misalnya saat stres atau menjelang haid',
            concern: {'jerawat': 1}),
        SkinOption('Jarang sekali', type: {'normal': 1}),
      ],
    ),
    SkinQuestion(
      'Bagaimana reaksi kulitmu saat mencoba produk baru?',
      [
        SkinOption('Sering merah, perih, atau gatal', type: {'sensitif': 3}),
        SkinOption('Kadang bereaksi pada produk tertentu',
            type: {'sensitif': 1}),
        SkinOption('Biasanya aman-aman saja', type: {'normal': 1}),
      ],
    ),
    SkinQuestion(
      'Apa keluhan yang paling ingin kamu atasi?',
      [
        SkinOption('Jerawat dan bekasnya', concern: {'jerawat': 2}),
        SkinOption('Wajah kusam dan tidak cerah', concern: {'kusam': 3}),
        SkinOption('Garis halus dan kulit kurang kenyal',
            concern: {'penuaan': 3}),
        SkinOption('Flek hitam atau warna kulit tidak merata',
            concern: {'flek': 3}),
        SkinOption('Kulit kering, kencang, dan mengelupas',
            type: {'kering': 1}, concern: {'dehidrasi': 3}),
        SkinOption('Tidak ada, hanya ingin menjaga kulit tetap sehat'),
      ],
    ),
    SkinQuestion(
      'Seberapa rutin kamu memakai sunscreen di siang hari?',
      [
        SkinOption('Setiap hari'),
        SkinOption('Kadang-kadang', concern: {'flek': 1, 'penuaan': 1}),
        SkinOption('Hampir tidak pernah',
            concern: {'flek': 2, 'penuaan': 1, 'kusam': 1}),
      ],
    ),
  ];

  /// Menghitung hasil dari jawaban (indeks opsi tiap pertanyaan).
  static AnalysisOutcome analyze(List<int> answers) {
    final typeScore = {for (final k in typeOrder) k: 0};
    final concernScore = {for (final k in concernOrder) k: 0};

    for (var i = 0; i < questions.length && i < answers.length; i++) {
      final option = questions[i].options[answers[i]];
      option.type.forEach((k, v) => typeScore[k] = (typeScore[k] ?? 0) + v);
      option.concern
          .forEach((k, v) => concernScore[k] = (concernScore[k] ?? 0) + v);
    }

    var bestType = typeOrder.first;
    for (final k in typeOrder) {
      if (typeScore[k]! > typeScore[bestType]!) bestType = k;
    }

    var bestConcern = concernOrder.first;
    for (final k in concernOrder) {
      if (concernScore[k]! > concernScore[bestConcern]!) bestConcern = k;
    }
    // Keluhan dianggap menonjol bila skornya minimal 2.
    if (concernScore[bestConcern]! < 2) bestConcern = 'none';

    return AnalysisOutcome(
      AnalysisRecord(
        date: DateTime.now(),
        skinType: bestType,
        concern: bestConcern,
      ),
      typeScore,
    );
  }

  // ------------------------------------------------------------
  // Informasi tipe kulit
  // ------------------------------------------------------------
  static const Map<String, SkinTypeInfo> types = {
    'kering': SkinTypeInfo(
      name: 'Kulit Kering',
      icon: Icons.water_drop_outlined,
      summary:
          'Produksi minyak (sebum) rendah sehingga kulit mudah terasa kencang, kasar, dan bersisik, terutama setelah mencuci muka.',
      dos: [
        'Gunakan pembersih lembut tanpa sabun keras',
        'Oleskan pelembap saat kulit masih sedikit lembap',
        'Cukupi kebutuhan air putih harian',
        'Gunakan humidifier bila sering berada di ruangan ber-AC',
      ],
      donts: [
        'Mencuci muka dengan air panas',
        'Memakai scrub kasar terlalu sering',
        'Memakai produk beralkohol tinggi',
      ],
      goodIngredients: [
        'Hyaluronic acid',
        'Ceramide',
        'Gliserin',
        'Squalane',
        'Panthenol (vitamin B5)',
      ],
      avoidIngredients: [
        'Alkohol denat',
        'Pewangi berlebih',
        'Sabun sulfat keras',
      ],
      cleanser: RoutineStep(
        'Cleanser krim / milk cleanser',
        'Pilih pembersih berbasis krim atau susu yang tidak membuat kulit terasa kesat. Pijat lembut 30-60 detik lalu bilas dengan air suhu ruang.',
      ),
      moisturizer: RoutineStep(
        'Pelembap tekstur krim',
        'Pilih krim dengan ceramide atau squalane untuk mengunci kelembapan. Oleskan saat wajah masih sedikit lembap.',
      ),
      sunscreen: RoutineStep(
        'Sunscreen SPF 30+ (hydrating)',
        'Pilih tekstur creamy yang melembapkan. Oleskan sekitar dua ruas jari untuk wajah dan leher, ulangi tiap 2-3 jam bila di luar ruangan.',
      ),
    ),
    'normal': SkinTypeInfo(
      name: 'Kulit Normal',
      icon: Icons.sentiment_satisfied_alt,
      summary:
          'Kondisi kulit seimbang: tidak terlalu berminyak maupun kering, pori halus, dan jarang bermasalah.',
      dos: [
        'Pertahankan rutinitas yang sederhana dan konsisten',
        'Gunakan sunscreen setiap hari',
        'Tidur cukup dan makan makanan bergizi',
      ],
      donts: [
        'Gonta-ganti produk terlalu sering',
        'Tidur dengan make up masih menempel',
        'Eksfoliasi berlebihan',
      ],
      goodIngredients: [
        'Vitamin C',
        'Hyaluronic acid',
        'Niacinamide',
        'Peptida',
      ],
      avoidIngredients: [
        'Scrub kasar',
        'Asam konsentrasi tinggi tanpa kebutuhan jelas',
      ],
      cleanser: RoutineStep(
        'Gentle cleanser',
        'Pembersih lembut ber-pH seimbang (sekitar 5,5). Pijat 30-60 detik lalu bilas bersih.',
      ),
      moisturizer: RoutineStep(
        'Pelembap lotion / gel-cream',
        'Pilih tekstur ringan sampai sedang yang nyaman dipakai sehari-hari.',
      ),
      sunscreen: RoutineStep(
        'Sunscreen SPF 30+',
        'Oleskan sekitar dua ruas jari sebagai langkah terakhir rutinitas pagi, dan ulangi tiap 2-3 jam bila di luar ruangan.',
      ),
    ),
    'berminyak': SkinTypeInfo(
      name: 'Kulit Berminyak',
      icon: Icons.opacity,
      summary:
          'Kelenjar minyak sangat aktif sehingga wajah mudah mengilap, pori tampak besar, dan lebih rentan komedo serta jerawat.',
      dos: [
        'Cuci muka 2 kali sehari dengan pembersih berbasis gel',
        'Tetap gunakan pelembap ringan (kulit berminyak tetap butuh hidrasi)',
        'Ganti sarung bantal secara rutin',
        'Pilih produk berlabel non-comedogenic',
      ],
      donts: [
        'Mencuci muka berlebihan (lebih dari 3 kali sehari)',
        'Memencet jerawat atau komedo sendiri',
        'Melewatkan pelembap',
      ],
      goodIngredients: [
        'Niacinamide',
        'Salicylic acid (BHA)',
        'Zinc PCA',
        'Clay mask (1 kali seminggu)',
        'Hyaluronic acid ringan',
      ],
      avoidIngredients: [
        'Minyak berat pada area berjerawat',
        'Pewangi kuat',
        'Scrub kasar',
      ],
      cleanser: RoutineStep(
        'Gel cleanser',
        'Pembersih berbasis gel/foam lembut yang mengangkat minyak berlebih tanpa membuat wajah terasa tertarik.',
      ),
      moisturizer: RoutineStep(
        'Gel moisturizer oil-free',
        'Tekstur ringan, oil-free, dan non-comedogenic. Tetap dipakai walaupun wajah terasa berminyak.',
      ),
      sunscreen: RoutineStep(
        'Sunscreen SPF 30+ (gel / matte)',
        'Pilih tekstur ringan dengan hasil akhir matte. Oleskan sekitar dua ruas jari dan ulangi tiap 2-3 jam bila di luar ruangan.',
      ),
    ),
    'kombinasi': SkinTypeInfo(
      name: 'Kulit Kombinasi',
      icon: Icons.tonality,
      summary:
          'Area T (dahi, hidung, dagu) cenderung berminyak, sedangkan pipi normal sampai kering.',
      dos: [
        'Sesuaikan perawatan: area T dan pipi punya kebutuhan berbeda',
        'Gunakan produk bertekstur ringan di seluruh wajah',
        'Pakai clay mask hanya di area T',
      ],
      donts: [
        'Memakai produk yang terlalu mengeringkan di seluruh wajah',
        'Memakai krim sangat tebal di area T',
        'Melewatkan pelembap',
      ],
      goodIngredients: [
        'Niacinamide',
        'Hyaluronic acid',
        'Gliserin',
        'BHA ringan (area T)',
        'Panthenol',
      ],
      avoidIngredients: [
        'Produk yang terlalu keras / mengeringkan',
        'Minyak berat pada area T',
      ],
      cleanser: RoutineStep(
        'Gentle gel cleanser',
        'Pembersih lembut ber-pH seimbang yang membersihkan area T tanpa membuat pipi kering.',
      ),
      moisturizer: RoutineStep(
        'Gel-cream moisturizer',
        'Tekstur gel-krim yang ringan. Boleh ditambah sedikit lapisan di pipi yang terasa kering.',
      ),
      sunscreen: RoutineStep(
        'Sunscreen SPF 30+ (ringan)',
        'Pilih tekstur fluid atau gel agar area T tidak terlalu berminyak. Oleskan sekitar dua ruas jari dan ulangi bila di luar ruangan.',
      ),
    ),
    'sensitif': SkinTypeInfo(
      name: 'Kulit Sensitif',
      icon: Icons.healing,
      summary:
          'Mudah merah, perih, atau gatal saat terkena produk baru, cuaca ekstrem, atau bahan tertentu. Skin barrier cenderung lemah.',
      dos: [
        'Patch test produk baru di area rahang atau belakang telinga selama 24-48 jam',
        'Kenalkan satu produk baru dalam satu waktu',
        'Pilih produk bebas pewangi (fragrance-free)',
      ],
      donts: [
        'Memakai banyak bahan aktif sekaligus',
        'Memakai scrub fisik',
        'Mencuci muka dengan air panas',
      ],
      goodIngredients: [
        'Centella asiatica (cica)',
        'Ceramide',
        'Panthenol',
        'Allantoin',
        'Oatmeal koloid',
      ],
      avoidIngredients: [
        'Pewangi / parfum',
        'Alkohol denat',
        'Essential oil',
        'Retinol atau asam berkonsentrasi tinggi tanpa arahan dokter',
      ],
      cleanser: RoutineStep(
        'Pembersih ultra-lembut',
        'Bebas pewangi, sabun, dan sulfat. Bilas dengan air suhu ruang lalu tepuk-tepuk kering dengan handuk bersih.',
      ),
      moisturizer: RoutineStep(
        'Barrier repair cream',
        'Krim dengan ceramide, panthenol, atau centella untuk menenangkan dan memperkuat skin barrier.',
      ),
      sunscreen: RoutineStep(
        'Mineral sunscreen SPF 30+',
        'Tabir surya mineral (zinc oxide / titanium dioxide) tanpa pewangi biasanya lebih bersahabat untuk kulit sensitif.',
      ),
    ),
  };

  // ------------------------------------------------------------
  // Informasi keluhan utama
  // ------------------------------------------------------------
  static const Map<String, ConcernInfo> concerns = {
    'jerawat': ConcernInfo(
      name: 'Jerawat & Komedo',
      icon: Icons.blur_on,
      summary:
          'Pori tersumbat oleh minyak dan sel kulit mati, kadang disertai peradangan akibat bakteri.',
      morning: RoutineStep(
        'Serum niacinamide 4-5%',
        'Membantu mengontrol minyak dan menenangkan kemerahan. Oleskan tipis setelah wajah bersih.',
      ),
      night: RoutineStep(
        'BHA (salicylic acid) 0,5-2%',
        'Mulai 2-3 malam per minggu untuk membersihkan pori. Hentikan sementara bila kulit perih atau mengelupas.',
      ),
      warning:
          'Jerawat meradang, bernanah, atau meninggalkan bekas dalam sebaiknya diperiksa dokter kulit. Jangan dipencet.',
    ),
    'kusam': ConcernInfo(
      name: 'Kulit Kusam',
      icon: Icons.brightness_low,
      summary:
          'Penumpukan sel kulit mati dan kurang hidrasi membuat kulit tampak tidak cerah.',
      morning: RoutineStep(
        'Serum vitamin C',
        'Antioksidan yang membantu mencerahkan dan melindungi dari radikal bebas. Mulai dari konsentrasi rendah bila baru mencoba.',
      ),
      night: RoutineStep(
        'AHA ringan (lactic / mandelic acid)',
        'Eksfoliasi kimiawi lembut 1-2 malam per minggu. Jangan digabung dengan retinol di malam yang sama.',
      ),
    ),
    'penuaan': ConcernInfo(
      name: 'Garis Halus & Penuaan',
      icon: Icons.hourglass_bottom,
      summary:
          'Produksi kolagen menurun sehingga muncul garis halus dan kulit kurang kenyal.',
      morning: RoutineStep(
        'Serum antioksidan (vitamin C / E)',
        'Membantu menangkal radikal bebas penyebab penuaan dini.',
      ),
      night: RoutineStep(
        'Retinol / retinal',
        'Mulai dengan konsentrasi rendah, 2 malam per minggu, lalu tingkatkan bertahap. Wajib sunscreen di pagi hari. Tidak dianjurkan untuk ibu hamil atau menyusui.',
      ),
    ),
    'flek': ConcernInfo(
      name: 'Flek Hitam & Hiperpigmentasi',
      icon: Icons.lens_blur,
      summary:
          'Produksi melanin berlebih akibat sinar UV, bekas jerawat, atau perubahan hormon.',
      morning: RoutineStep(
        'Serum vitamin C',
        'Membantu menyamarkan noda gelap. Pasangkan dengan sunscreen yang disiplin agar flek tidak bertambah gelap.',
      ),
      night: RoutineStep(
        'Azelaic acid / alpha arbutin',
        'Menyamarkan noda gelap secara bertahap. Hasil umumnya terlihat setelah 8-12 minggu pemakaian konsisten.',
      ),
      warning:
          'Flek yang cepat membesar, berubah bentuk, atau berdarah perlu segera diperiksakan ke dokter.',
    ),
    'dehidrasi': ConcernInfo(
      name: 'Dehidrasi & Kulit Mengelupas',
      icon: Icons.water_drop,
      summary:
          'Kulit kekurangan air dan skin barrier terganggu sehingga terasa kencang dan bersisik.',
      morning: RoutineStep(
        'Serum hyaluronic acid',
        'Oleskan pada kulit yang masih lembap, lalu kunci dengan pelembap.',
      ),
      night: RoutineStep(
        'Krim barrier (ceramide + panthenol)',
        'Pakai sedikit lebih tebal di malam hari. Hindari bahan aktif keras sampai kulit pulih.',
      ),
    ),
    'none': ConcernInfo(
      name: 'Tidak Ada Keluhan Menonjol',
      icon: Icons.favorite_border,
      summary:
          'Kulitmu tidak punya masalah yang menonjol. Fokus pada menjaga kulit tetap sehat dan terlindungi.',
      morning: RoutineStep(
        'Serum antioksidan ringan',
        'Opsional untuk perlindungan tambahan dari radikal bebas, misalnya vitamin C atau vitamin E.',
      ),
      night: RoutineStep(
        'Serum hidrasi',
        'Serum dengan hyaluronic acid atau panthenol untuk menjaga kelembapan semalaman.',
      ),
    ),
  };

  static SkinTypeInfo typeInfo(String key) => types[key] ?? types['normal']!;

  static ConcernInfo concernInfo(String key) =>
      concerns[key] ?? concerns['none']!;

  static const _oilCleanse = RoutineStep(
    'Pembersih minyak / micellar water',
    'Langkah pertama untuk mengangkat sunscreen dan make up. Boleh dilewati bila seharian tidak memakai keduanya.',
  );

  /// Rutinitas pagi & malam berdasarkan tipe kulit dan keluhan utama.
  static Map<String, List<RoutineStep>> routine(String type, String concern) {
    final t = typeInfo(type);
    final c = concernInfo(concern);
    return {
      'pagi': [t.cleanser, c.morning, t.moisturizer, t.sunscreen],
      'malam': [_oilCleanse, t.cleanser, c.night, t.moisturizer],
    };
  }

  // ------------------------------------------------------------
  // Rekomendasi skincare personal
  // ------------------------------------------------------------
  static const Map<String, List<String>> _cleanserIngredients = {
    'kering': ['Gliserin', 'Ceramide', 'Tanpa sulfat keras'],
    'normal': ['pH seimbang (sekitar 5,5)', 'Gliserin', 'Tanpa pewangi kuat'],
    'berminyak': ['Salicylic acid ringan', 'Zinc PCA', 'Tanpa pewangi kuat'],
    'kombinasi': ['pH seimbang (sekitar 5,5)', 'Gliserin', 'Tanpa sulfat keras'],
    'sensitif': ['Centella asiatica', 'Panthenol', 'Fragrance-free'],
  };

  static const Map<String, List<String>> _moisturizerIngredients = {
    'kering': ['Ceramide', 'Squalane', 'Shea butter'],
    'normal': ['Hyaluronic acid', 'Gliserin'],
    'berminyak': ['Hyaluronic acid', 'Niacinamide', 'Tekstur oil-free'],
    'kombinasi': ['Hyaluronic acid', 'Gliserin', 'Panthenol'],
    'sensitif': ['Ceramide', 'Panthenol', 'Centella asiatica'],
  };

  static const Map<String, List<String>> _morningIngredients = {
    'jerawat': ['Niacinamide 4-5%', 'Zinc PCA'],
    'kusam': ['Vitamin C', 'Niacinamide'],
    'penuaan': ['Vitamin C', 'Vitamin E'],
    'flek': ['Vitamin C', 'Niacinamide'],
    'dehidrasi': ['Hyaluronic acid', 'Gliserin'],
    'none': ['Vitamin C (konsentrasi rendah)', 'Hyaluronic acid'],
  };

  static const Map<String, List<String>> _nightIngredients = {
    'jerawat': ['Salicylic acid (BHA) 0,5-2%', 'Azelaic acid'],
    'kusam': ['Lactic acid', 'Mandelic acid'],
    'penuaan': ['Retinol / retinal', 'Peptida'],
    'flek': ['Azelaic acid', 'Alpha arbutin'],
    'dehidrasi': ['Ceramide', 'Panthenol'],
    'none': ['Hyaluronic acid', 'Panthenol'],
  };

  /// Paket produk skincare yang direkomendasikan sesuai tipe kulit & keluhan.
  static List<SkincareItem> recommendations(String type, String concern) {
    final t = typeInfo(type);
    final c = concernInfo(concern);
    final sunscreenIngredients = type == 'sensitif'
        ? const ['Zinc oxide', 'Titanium dioxide', 'SPF 30+']
        : const ['SPF 30+', 'Broad spectrum / PA+++'];

    return [
      SkincareItem(
        category: 'Pembersih Wajah',
        icon: Icons.clean_hands_outlined,
        productType: t.cleanser.title,
        howToChoose: t.cleanser.detail,
        ingredients: _cleanserIngredients[type] ?? const [],
        when: 'Pagi & malam',
      ),
      SkincareItem(
        category: 'Serum Pagi',
        icon: Icons.wb_sunny_outlined,
        productType: c.morning.title,
        howToChoose: c.morning.detail,
        ingredients: _morningIngredients[concern] ?? const [],
        when: 'Pagi, sebelum pelembap',
      ),
      SkincareItem(
        category: 'Treatment Malam',
        icon: Icons.nightlight_outlined,
        productType: c.night.title,
        howToChoose: c.night.detail,
        ingredients: _nightIngredients[concern] ?? const [],
        when: 'Malam, sesuai frekuensi yang dianjurkan',
      ),
      SkincareItem(
        category: 'Pelembap',
        icon: Icons.water_drop_outlined,
        productType: t.moisturizer.title,
        howToChoose: t.moisturizer.detail,
        ingredients: _moisturizerIngredients[type] ?? const [],
        when: 'Pagi & malam',
      ),
      SkincareItem(
        category: 'Sunscreen',
        icon: Icons.beach_access_outlined,
        productType: t.sunscreen.title,
        howToChoose: t.sunscreen.detail,
        ingredients: sunscreenIngredients,
        when: 'Pagi, langkah terakhir',
      ),
    ];
  }

  // ------------------------------------------------------------
  // Dokter (data contoh)
  // ------------------------------------------------------------
  static const List<Doctor> doctors = [
    Doctor('dr. Aulia Rahma, Sp.DV', 'Jerawat & Skin Barrier', '9 tahun', 4.9,
        120000),
    Doctor('dr. Bima Prakoso, Sp.DV', 'Anti-Aging & Peremajaan Kulit',
        '12 tahun', 4.8, 150000),
    Doctor('dr. Citra Lestari', 'Kulit Sensitif & Dermatitis', '6 tahun', 4.7,
        90000),
    Doctor('dr. Dimas Anggara, Sp.DV', 'Flek & Hiperpigmentasi', '8 tahun',
        4.8, 130000),
  ];

  static const List<String> timeSlots = [
    '09:00',
    '10:30',
    '13:00',
    '15:30',
    '19:00',
  ];

  static const List<String> consultModes = [
    'Chat',
    'Video Call',
  ];

  // ------------------------------------------------------------
  // Tips perawatan
  // ------------------------------------------------------------
  static const List<TipArticle> tips = [
    TipArticle(
      'Urutan skincare yang benar',
      'Pagi: cleanser, serum, pelembap, lalu sunscreen. Malam: pembersih minyak (bila memakai sunscreen atau make up), cleanser, serum atau treatment, lalu pelembap. Aturan umumnya, pakai produk dari tekstur paling encer ke paling kental.',
    ),
    TipArticle(
      'Kenapa sunscreen wajib dipakai setiap hari',
      'Sinar UV adalah penyebab utama penuaan dini dan flek hitam, bahkan saat mendung atau di dalam ruangan dekat jendela. Gunakan SPF 30 atau lebih, oleskan sekitar dua ruas jari untuk wajah dan leher, lalu ulangi setiap 2-3 jam bila beraktivitas di luar ruangan.',
    ),
    TipArticle(
      'Cara melakukan patch test',
      'Oleskan sedikit produk baru di area rahang atau belakang telinga, lalu tunggu 24-48 jam. Bila muncul merah, gatal, atau bengkak, jangan dipakai di wajah. Lakukan patch test satu produk dalam satu waktu agar penyebab reaksi mudah dikenali.',
    ),
    TipArticle(
      'Apa itu skin barrier dan cara menjaganya',
      'Skin barrier adalah lapisan terluar kulit yang menahan air dan melindungi dari iritan. Tanda barrier terganggu: kulit perih, kemerahan, mengelupas, atau terasa tidak nyaman saat memakai produk biasa. Hentikan bahan aktif keras, pakai pembersih lembut, dan perbanyak pelembap dengan ceramide.',
    ),
    TipArticle(
      'Mitos: kulit berminyak tidak perlu pelembap',
      'Kulit berminyak tetap membutuhkan hidrasi. Kulit yang kekurangan air justru dapat memproduksi minyak lebih banyak. Pilih pelembap gel yang ringan, oil-free, dan non-comedogenic.',
    ),
    TipArticle(
      'Kebiasaan harian yang memengaruhi kulit',
      'Tidur cukup, kelola stres, minum air putih, ganti sarung bantal secara rutin, bersihkan layar ponsel, dan hindari menyentuh wajah dengan tangan kotor. Kebiasaan kecil ini ikut menentukan kondisi kulit.',
    ),
    TipArticle(
      'Kapan sebaiknya ke dokter kulit',
      'Segera konsultasi bila jerawat meradang parah atau berbekas dalam, kulit bengkak atau bernanah, ada reaksi alergi, tahi lalat berubah bentuk atau warna, atau masalah tidak membaik setelah 6-8 minggu perawatan yang konsisten.',
    ),
    TipArticle(
      'Perlukah double cleansing?',
      'Double cleansing (pembersih minyak lalu cleanser) berguna bila kamu memakai sunscreen tahan air atau make up. Bila seharian tidak memakai keduanya, satu kali cleanser lembut sudah cukup.',
    ),
  ];

  // ------------------------------------------------------------
  // Kamus bahan aktif
  // ------------------------------------------------------------
  static const List<Ingredient> ingredients = [
    Ingredient(
      'Niacinamide (vitamin B3)',
      'Pengontrol minyak & penenang',
      'Membantu mengontrol minyak, menyamarkan pori, dan menenangkan kemerahan.',
      'Konsentrasi 2-5% dipakai pagi dan/atau malam setelah membersihkan wajah.',
      'Konsentrasi tinggi dapat memicu iritasi pada sebagian orang.',
    ),
    Ingredient(
      'Vitamin C (ascorbic acid)',
      'Antioksidan & pencerah',
      'Menangkal radikal bebas, membantu mencerahkan, dan menyamarkan noda gelap.',
      'Dipakai pagi hari sebelum pelembap dan sunscreen.',
      'Bisa terasa menyengat di kulit sensitif. Mulai dari konsentrasi rendah.',
    ),
    Ingredient(
      'Retinol',
      'Turunan vitamin A',
      'Mempercepat regenerasi sel, membantu garis halus, tekstur, dan jerawat.',
      'Malam hari, mulai 2 kali seminggu dengan sedikit produk.',
      'Dapat menyebabkan kering dan mengelupas. Wajib sunscreen. Tidak untuk ibu hamil atau menyusui.',
    ),
    Ingredient(
      'Salicylic acid (BHA)',
      'Eksfoliasi pori',
      'Larut dalam minyak sehingga dapat membersihkan pori dan membantu komedo serta jerawat.',
      'Konsentrasi 0,5-2%, mulai 2-3 kali seminggu.',
      'Dapat mengeringkan. Hati-hati bila alergi aspirin atau sedang hamil.',
    ),
    Ingredient(
      'AHA (lactic / glycolic / mandelic acid)',
      'Eksfoliasi permukaan',
      'Mengangkat sel kulit mati sehingga kulit tampak lebih cerah dan halus.',
      'Malam hari, 1-2 kali seminggu.',
      'Meningkatkan sensitivitas terhadap matahari. Jangan digabung dengan retinol di malam yang sama.',
    ),
    Ingredient(
      'Hyaluronic acid',
      'Humektan / pelembap',
      'Menarik dan menahan air di kulit sehingga lebih lembap dan kenyal.',
      'Oleskan pada kulit yang masih lembap, lalu tutup dengan pelembap.',
      'Umumnya aman untuk semua tipe kulit.',
    ),
    Ingredient(
      'Ceramide',
      'Penguat skin barrier',
      'Memperkuat lapisan pelindung kulit dan mengurangi kehilangan air.',
      'Pada pelembap atau krim, pagi dan malam.',
      'Umumnya aman, cocok untuk kulit kering dan sensitif.',
    ),
    Ingredient(
      'Azelaic acid',
      'Penyamar noda & anti-radang',
      'Membantu jerawat, kemerahan, dan noda bekas jerawat.',
      'Pagi atau malam, tipis-tipis pada wajah bersih.',
      'Dapat terasa gatal atau perih di awal pemakaian.',
    ),
    Ingredient(
      'Centella asiatica (cica)',
      'Penenang kulit',
      'Menenangkan kulit yang kemerahan atau iritasi dan membantu pemulihan barrier.',
      'Pada toner, serum, atau krim; aman dipakai pagi dan malam.',
      'Hentikan bila muncul reaksi alergi.',
    ),
    Ingredient(
      'Sunscreen (SPF)',
      'Pelindung UV',
      'Melindungi dari sinar UV penyebab flek, penuaan dini, dan risiko kanker kulit.',
      'Setiap pagi sebagai langkah terakhir, ulangi tiap 2-3 jam saat di luar ruangan.',
      'Pilih SPF 30 atau lebih dan bersihkan dengan benar di malam hari.',
    ),
  ];
}
