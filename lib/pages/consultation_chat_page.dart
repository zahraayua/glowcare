import 'package:flutter/material.dart';

import '../models/skin_data.dart';
import '../models/user_model.dart';
import '../services/glow_bot.dart';
import '../services/storage_service.dart';
import '../theme/glow_theme.dart';
import 'recommendation_page.dart';

class _ChatMessage {
  final String text;
  final bool fromBot;

  const _ChatMessage(this.text, {required this.fromBot});
}

/// Chat konsultasi dengan asisten GlowCare (Glowie).
class ConsultationChatPage extends StatefulWidget {
  final UserModel user;

  const ConsultationChatPage({super.key, required this.user});

  @override
  State<ConsultationChatPage> createState() => _ConsultationChatPageState();
}

class _ConsultationChatPageState extends State<ConsultationChatPage> {
  final List<_ChatMessage> _messages = [];
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scroll = ScrollController();
  bool _typing = false;
  String? _skinTypeName;

  @override
  void initState() {
    super.initState();
    final firstName = widget.user.fullName.trim().split(' ').first;
    _messages.add(
      _ChatMessage(
        'Halo $firstName! Aku Glowie, asisten konsultasi perawatan wajah GlowCare. '
        'Ceritakan keluhan kulitmu atau pilih topik di bawah.',
        fromBot: true,
      ),
    );
    _loadSkinType();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadSkinType() async {
    final record = await StorageService.getLatestAnalysis(widget.user.username);
    if (!mounted || record == null) return;
    setState(() => _skinTypeName = SkinData.typeInfo(record.skinType).name);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String text) async {
    final message = text.trim();
    if (message.isEmpty || _typing) return;

    setState(() {
      _messages.add(_ChatMessage(message, fromBot: false));
      _typing = true;
    });
    _controller.clear();
    _scrollToBottom();

    await Future.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    setState(() {
      _messages.add(
        _ChatMessage(
          GlowBot.reply(message, skinTypeName: _skinTypeName),
          fromBot: true,
        ),
      );
      _typing = false;
    });
    _scrollToBottom();
  }

  Widget _bubble(String text, {required bool fromBot, bool italic = false}) {
    final maxWidth = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: fromBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: BoxConstraints(maxWidth: maxWidth),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: fromBot ? Colors.white : GlowColors.roseDeep,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(fromBot ? 4 : 18),
            bottomRight: Radius.circular(fromBot ? 18 : 4),
          ),
          boxShadow: glowShadow,
        ),
        child: Text(
          text,
          style: TextStyle(
            color: fromBot ? GlowColors.plum : Colors.white,
            fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final itemCount = _messages.length + (_typing ? 1 : 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Chat Konsultasi')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: GlowColors.mint,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: const Text(
              'Saran bersifat edukatif dan bukan pengganti diagnosis dokter.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: itemCount,
              itemBuilder: (context, i) {
                if (i >= _messages.length) {
                  return _bubble('Glowie sedang mengetik...',
                      fromBot: true, italic: true);
                }
                final m = _messages[i];
                return _bubble(m.text, fromBot: m.fromBot);
              },
            ),
          ),
          if (_messages.any((m) => !m.fromBot))
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RecommendationPage(user: widget.user),
                    ),
                  ),
                  icon: const Icon(Icons.auto_awesome, size: 18),
                  label: const Text('Lihat rekomendasi skincare untukku'),
                ),
              ),
            ),
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              itemCount: GlowBot.quickTopics.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final topic = GlowBot.quickTopics[i];
                return ActionChip(
                  label: Text(topic),
                  backgroundColor: GlowColors.yellow,
                  onPressed: () => _send(topic),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: const InputDecoration(
                        hintText: 'Tulis keluhan kulitmu...',
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: GlowColors.roseDeep,
                    ),
                    onPressed: () => _send(_controller.text),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
