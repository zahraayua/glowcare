import 'package:flutter/material.dart';

import '../models/glow_models.dart';
import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import '../utils/format.dart';
import 'about_page.dart';
import 'booking_page.dart';
import 'consultation_chat_page.dart';
import 'history_page.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'recommendation_page.dart';
import 'routine_page.dart';
import 'skin_analysis_page.dart';
import 'tips_page.dart';
import '../services/auth_service.dart';

class DashboardPage extends StatefulWidget {
  final UserModel user;

  const DashboardPage({super.key, required this.user});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _MenuItem {
  final String title;
  final IconData icon;
  final Color color;
  final Widget Function() page;

  const _MenuItem(this.title, this.icon, this.color, this.page);
}

class _DashboardPageState extends State<DashboardPage> {
  AnalysisRecord? _latest;
  Booking? _nextBooking;
  int _routineDone = 0;
  int _routineTotal = 0;

  late final List<_MenuItem> _menus = [
    _MenuItem('Analisis Kulit', Icons.face_retouching_natural, GlowColors.mint,
        () => SkinAnalysisPage(user: widget.user)),
    _MenuItem('Chat Konsultasi', Icons.chat_bubble_outline, GlowColors.sky,
        () => ConsultationChatPage(user: widget.user)),
    _MenuItem('Booking Dokter', Icons.event_available_outlined,
        GlowColors.lavender, () => BookingPage(user: widget.user)),
    _MenuItem('Rekomendasi Skincare', Icons.auto_awesome, GlowColors.rose,
        () => RecommendationPage(user: widget.user)),
    _MenuItem('Rutinitas', Icons.checklist, GlowColors.peach,
        () => RoutinePage(user: widget.user)),
    _MenuItem('Tips & Bahan', Icons.menu_book_outlined, GlowColors.mint,
        () => const TipsPage()),
    _MenuItem('Riwayat', Icons.history, GlowColors.sky,
        () => HistoryPage(user: widget.user)),
    _MenuItem('Profil', Icons.person_outline, GlowColors.peach,
        () => ProfilePage(user: widget.user)),
    _MenuItem('Tentang GlowCare', Icons.spa_outlined, GlowColors.yellow,
        () => const AboutPage()),
  ];

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    final u = widget.user.username;
    final latest = await StorageService.getLatestAnalysis(u);
    final bookings = await StorageService.getBookings(u);
    final done =
        await StorageService.getRoutineDone(u, dateKey(DateTime.now()));
    if (!mounted) return;

    final now = DateTime.now();
    Booking? next;
    for (final b in bookings) {
      if (b.dateTime.isAfter(now)) {
        next = b;
        break; // daftar sudah terurut menurut waktu
      }
    }

    var total = 0;
    if (latest != null) {
      final routine = SkinData.routine(latest.skinType, latest.concern);
      total = routine.values.fold<int>(0, (a, l) => a + l.length);
    }

    setState(() {
      _latest = latest;
      _nextBooking = next;
      _routineTotal = total;
      _routineDone = done.length > total ? total : done.length;
    });
  }

  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (mounted) _loadSummary();
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GlowColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Logout'),
        content: const Text('Apakah Anda yakin ingin keluar?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await AuthService.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
            child: const Text(
              'Ya',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard() {
    final latest = _latest;
    if (latest == null) {
      return GlowCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Kondisi Kulitmu', icon: Icons.face_3),
            const SizedBox(height: 8),
            const Text(
              'Kamu belum melakukan analisis kulit. Yuk kenali tipe kulit dan keluhan utamamu.',
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: () => _open(SkinAnalysisPage(user: widget.user)),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Mulai Analisis'),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final type = SkinData.typeInfo(latest.skinType);
    final concern = SkinData.concernInfo(latest.concern);
    return GlowCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Kondisi Kulitmu', icon: Icons.face_3),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TagPill(type.name, color: GlowColors.mint),
              TagPill(concern.name, color: GlowColors.lavender),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Rutinitas hari ini: $_routineDone dari $_routineTotal langkah',
            style: const TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _routineTotal == 0 ? 0 : _routineDone / _routineTotal,
              minHeight: 10,
              backgroundColor: GlowColors.yellow,
              color: GlowColors.roseDeep,
            ),
          ),
          if (_nextBooking != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(Icons.event, size: 18, color: GlowColors.roseDeep),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Janji berikutnya: ${_nextBooking!.doctor}, '
                    '${formatDate(_nextBooking!.date)} pukul ${_nextBooking!.time}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _tipCard() {
    final tips = SkinData.tips;
    final tip = tips[DateTime.now().difference(DateTime(2024)).inDays % tips.length];
    return GlowCard(
      color: GlowColors.yellow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle('Tips Hari Ini', icon: Icons.lightbulb_outline),
          const SizedBox(height: 8),
          Text(tip.title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            tip.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _open(const TipsPage()),
              child: const Text('Baca selengkapnya'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            GlowHeader(
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.of(context).padding.top + 16,
                12,
                28,
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.face_3, size: 38, color: GlowColors.roseDeep),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Selamat Datang di GlowCare',
                          style: TextStyle(fontSize: 13),
                        ),
                                                Text(
                          'Halo, ${user.fullName}!',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          user.email,
                          style: const TextStyle(color: GlowColors.plumLight),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Logout',
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                children: [
                  _summaryCard(),
                  const SizedBox(height: 16),
                  _tipCard(),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: SectionTitle('Menu Utama'),
                  ),
                ],
              ),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              itemCount: _menus.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, i) {
                final m = _menus[i];
                return InkWell(
                  onTap: () => _open(m.page()),
                  borderRadius: BorderRadius.circular(24),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: glowShadow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: m.color,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(m.icon, size: 30, color: GlowColors.plum),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            m.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
