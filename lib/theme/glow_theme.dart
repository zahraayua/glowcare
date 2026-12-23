import 'package:flutter/material.dart';

/// Palet warna pastel GlowCare (dipakai di semua halaman).
class GlowColors {
  static const yellow = Color(0xFFFFE9A8);
  static const background = Color(0xFFFFFBF0);
  static const rose = Color(0xFFF7B6CB);
  static const roseDeep = Color(0xFFE98BAB);
  static const roseSoft = Color(0xFFFDE4EC);
  static const plum = Color(0xFF5E3B4D);
  static const plumLight = Color(0xFF9A7486);
  static const mint = Color(0xFFCDEFE1);
  static const lavender = Color(0xFFE2D6F7);
  static const peach = Color(0xFFFFD9C2);
  static const sky = Color(0xFFCFE6F7);
  static const success = Color(0xFF81C784);
  static const error = Color(0xFFE57373);
}

const glowGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [GlowColors.yellow, GlowColors.rose],
);

const glowShadow = [
  BoxShadow(color: Color(0x1A5E3B4D), blurRadius: 14, offset: Offset(0, 6)),
];

/// Header gradasi dengan sudut bawah membulat.
class GlowHeader extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const GlowHeader({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 32),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: const BoxDecoration(
        gradient: glowGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: child,
    );
  }
}

/// Kartu putih dengan bayangan lembut.
class GlowCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const GlowCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: glowShadow,
      ),
      child: child,
    );
  }
}

/// Judul bagian dengan ikon kecil.
class SectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;

  const SectionTitle(this.text, {super.key, this.icon = Icons.favorite});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: GlowColors.roseDeep, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: GlowColors.plum,
            ),
          ),
        ),
      ],
    );
  }
}

/// Label kecil berwarna (tag).
class TagPill extends StatelessWidget {
  final String text;
  final Color color;

  const TagPill(this.text, {super.key, this.color = GlowColors.mint});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: GlowColors.plum),
      ),
    );
  }
}

/// Tampilan kosong (belum ada data).
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: GlowColors.yellow,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 44, color: GlowColors.plum),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: GlowColors.plum,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: GlowColors.plumLight),
            ),
            if (action != null) ...[
              const SizedBox(height: 18),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

void showGlowSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? GlowColors.error : GlowColors.success,
    ),
  );
}
