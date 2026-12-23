import 'package:flutter/material.dart';

import '../models/skin_data.dart';
import '../theme/glow_theme.dart';

/// Tips perawatan + kamus bahan aktif skincare.
class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  Widget _expandable({
    required String title,
    String? subtitle,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: glowShadow,
      ),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: const TextStyle(color: GlowColors.plumLight, fontSize: 13),
              ),
        children: children,
      ),
    );
  }

  Widget _labeled(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tips & Bahan Skincare'),
          bottom: const TabBar(
            labelColor: GlowColors.plum,
            indicatorColor: GlowColors.roseDeep,
            tabs: [
              Tab(icon: Icon(Icons.lightbulb_outline), text: 'Tips'),
              Tab(icon: Icon(Icons.science_outlined), text: 'Kamus Bahan'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final t in SkinData.tips)
                  _expandable(title: t.title, children: [Text(t.body)]),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                for (final i in SkinData.ingredients)
                  _expandable(
                    title: i.name,
                    subtitle: i.category,
                    children: [
                      _labeled('Manfaat', i.benefit),
                      _labeled('Cara pakai', i.usage),
                      _labeled('Perhatian', i.caution),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
