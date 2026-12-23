import 'package:flutter/material.dart';

import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';

/// Profil pengguna + ringkasan aktivitas perawatan.
class ProfilePage extends StatefulWidget {
  final UserModel user;

  const ProfilePage({super.key, required this.user});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _skinType = 'Belum dianalisis';
  String _concern = '-';
  int _analysisCount = 0;
  int _bookingCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final u = widget.user.username;
    final history = await StorageService.getHistory(u);
    final bookings = await StorageService.getBookings(u);
    if (!mounted) return;
    setState(() {
      if (history.isNotEmpty) {
        _skinType = SkinData.typeInfo(history.first.skinType).name;
        _concern = SkinData.concernInfo(history.first.concern).name;
      }
      _analysisCount = history.length;
      _bookingCount = bookings.length;
    });
  }

  Widget _infoTile(IconData icon, String title, String value, Color color) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color,
        child: Icon(icon, color: GlowColors.plum),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 13, color: GlowColors.plumLight),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil Pengguna')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            GlowHeader(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 56,
                      backgroundColor: GlowColors.background,
                      child: Icon(
                        Icons.face_3,
                        size: 70,
                        color: GlowColors.roseDeep,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    user.fullName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '@${user.username}',
                    style: const TextStyle(color: GlowColors.plumLight),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GlowCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _infoTile(Icons.badge_outlined, 'Nama Lengkap',
                            user.fullName, GlowColors.mint),
                        const Divider(height: 0),
                        _infoTile(Icons.person_outline, 'Username',
                            user.username, GlowColors.sky),
                        const Divider(height: 0),
                        _infoTile(Icons.email_outlined, 'Email',
                            user.email.isEmpty ? '-' : user.email,
                            GlowColors.peach),
                        const Divider(height: 0),
                        _infoTile(Icons.face_retouching_natural, 'Tipe Kulit',
                            _skinType, GlowColors.lavender),
                        const Divider(height: 0),
                        _infoTile(Icons.healing, 'Keluhan Utama', _concern,
                            GlowColors.yellow),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _stat('Analisis', _analysisCount, GlowColors.mint),
                      const SizedBox(width: 12),
                      _stat('Janji', _bookingCount, GlowColors.sky),
                    ],
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Kembali ke Dashboard'),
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

  Widget _stat(String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Text(
              '$value',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
