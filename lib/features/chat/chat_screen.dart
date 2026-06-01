import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../services/auth_service.dart';
import '../../services/chat_service.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msg = TextEditingController();
  final _scroll = ScrollController();

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void dispose() {
    _msg.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _formatChatTime(dynamic ts) {
    if (ts is Timestamp) {
      final d = ts.toDate();
      return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  Future<void> _send() async {
    final text = _msg.text.trim();
    final uid = _uid;
    if (text.isEmpty || uid == null) return;
    final toSend = text;
    _msg.clear();
    try {
      await ChatService.instance.sendStudentMessage(
        threadId: uid,
        senderId: uid,
        text: toSend,
      );
    } catch (e) {
      if (mounted) {
        _msg.text = toSend;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AuthService.userMessage(e), style: GoogleFonts.cairo()),
            backgroundColor: kRed,
          ),
        );
      }
      return;
    }
    Future.delayed(const Duration(milliseconds: 150), () {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      body: SafeArea(child: Column(children: [
        Container(color: kDarkCard, padding: const EdgeInsets.all(16), child: Row(children: [
          Stack(children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(gradient: const LinearGradient(colors: [kNavy, kNavyLight]), borderRadius: BorderRadius.circular(14)),
              child: Center(child: Text('GU', style: GoogleFonts.cairo(color: kGold, fontWeight: FontWeight.w800, fontSize: 16)))),
            Positioned(bottom: 1, right: 1, child: Container(width: 11, height: 11,
              decoration: BoxDecoration(color: kGreen, shape: BoxShape.circle, border: Border.all(color: app.card, width: 2)))),
          ]),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(app.t('مكتب GoUni', 'GoUni Office'), style: GoogleFonts.cairo(fontSize: 15, fontWeight: FontWeight.w700, color: app.text)),
            Text(app.t('● متصل الآن', '● Online now'), style: GoogleFonts.cairo(fontSize: 11, color: kGreen)),
          ]),
        ])),
        Expanded(child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: _uid == null
              ? null
              : ChatService.instance.messagesForThread(_uid!).snapshots(),
          builder: (context, snap) {
            if (_uid == null) {
              return Center(child: Text(app.t('يجب تسجيل الدخول', 'Please sign in'), style: GoogleFonts.cairo(color: app.subText)));
            }
            if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: kGold, strokeWidth: 2));
            final msgs = snap.data!.docs;
            if (msgs.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, size: 56, color: kTextSecondary),
                    const SizedBox(height: 12),
                    Text(
                      app.t('ابدأ محادثة مع المكتب', 'Start a chat with the office'),
                      style: GoogleFonts.cairo(color: kTextSecondary, fontSize: 15),
                    ),
                  ],
                ),
              );
            }
            return ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: msgs.length,
              itemBuilder: (_, i) {
                final m = msgs[i].data();
                final isMine = m['senderId'] == _uid;
                final time = _formatChatTime(m['timestamp']);
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 300),
                  builder: (_, opacity, child) => Opacity(opacity: opacity, child: child),
                  child: Align(
                  alignment: isMine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
                    child: Column(
                      crossAxisAlignment:
                          isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                      children: [
                        if (!isMine)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4, right: 4),
                            child: Text(
                              app.t('مكتب GoUni', 'GoUni Office'),
                              style: GoogleFonts.cairo(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: kGold,
                              ),
                            ),
                          ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isMine ? kNavy : app.card,
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(16),
                              topRight: const Radius.circular(16),
                              bottomLeft: Radius.circular(isMine ? 16 : 4),
                              bottomRight: Radius.circular(isMine ? 4 : 16),
                            ),
                            border: isMine ? null : Border.all(color: app.border),
                          ),
                          child: Text(
                            m['text'] ?? '',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              color: isMine ? Colors.white : app.text,
                            ),
                          ),
                        ),
                        if (time.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                            child: Text(
                              time,
                              style: GoogleFonts.cairo(fontSize: 10, color: app.subText),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                );
              },
            );
          })),
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: kDarkCard, border: Border(top: BorderSide(color: kDarkBorder, width: 0.5))),
          child: Row(children: [
            GestureDetector(onTap: _send, child: Container(width: 44, height: 44,
              decoration: BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.arrow_upward_rounded, color: kNavy, size: 22))),
            const SizedBox(width: 10),
            Expanded(child: TextField(controller: _msg, textAlign: TextAlign.start, style: GoogleFonts.cairo(fontSize: 14, color: app.text),
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(hintText: app.t('اكتب رسالة...', 'Type a message...'),
                hintStyle: GoogleFonts.cairo(color: app.subText, fontSize: 13),
                filled: true, fillColor: app.bg,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)))),
          ])),
      ])),
    );
  }
}
