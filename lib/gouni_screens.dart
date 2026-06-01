import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'core/constants/app_colors.dart';
import 'core/l10n/app_locale.dart';
import 'core/l10n/localized_field.dart';
import 'shared/widgets/app_drawer.dart';
import 'shared/widgets/cyber_ui.dart';
import 'features/admin/add_university_screen.dart';
import 'features/admin/admin_students_tab.dart';
import 'features/admin/admin_team_tab.dart';
import 'features/admin/admin_content_tab.dart';
import 'features/admin/admin_payments_tab.dart';
import 'features/admin/admin_settings_screen.dart';
import 'features/admin/admin_packages_tab.dart';
import 'services/admin_create_student_service.dart';
import 'services/admin_notification_service.dart';
import 'services/admin_permissions_service.dart';
import 'services/admin_request_service.dart';
import 'features/admin/admin_packages_tab.dart';
import 'services/auth_service.dart';
import 'services/chat_service.dart';
import 'services/urgent_service.dart';
import 'features/home/settings_screen.dart';

// ==================== ADMIN ====================
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});
  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AdminNotificationService.instance.attach(context);
    });
  }

  @override
  void dispose() {
    AdminNotificationService.instance.detach();
    super.dispose();
  }

  List<({IconData icon, String label, Widget body, bool fab, VoidCallback? onFab})> _sections(
    AdminPermissions perms,
  ) {
    return [
      (
        icon: Icons.people_rounded,
        label: app.t('الطلاب', 'Students'),
        body: AdminStudentsTab(permissions: perms),
        fab: perms.canAddStudents,
        onFab: perms.canAddStudents ? () => _addStudent(context) : null,
      ),
      if (perms.canManageUniversities)
        (
          icon: Icons.school_rounded,
          label: app.t('الجامعات', 'Universities'),
          body: const AdminUnisTab(),
          fab: true,
          onFab: () => _addUni(context),
        ),
      (
        icon: Icons.chat_rounded,
        label: app.t('الشات', 'Chat'),
        body: const AdminChatTab(),
        fab: false,
        onFab: null,
      ),
      if (perms.canVerifyPayments)
        (
          icon: Icons.payments_rounded,
          label: app.t('المدفوعات', 'Payments'),
          body: const AdminPaymentsTab(),
          fab: false,
          onFab: null,
        ),
      if (perms.canManageTeam)
        (
          icon: Icons.admin_panel_settings_rounded,
          label: app.t('فريق العمل', 'Admin team'),
          body: const AdminTeamTab(),
          fab: false,
          onFab: null,
        ),
      if (perms.isSuperAdmin)
        (
          icon: Icons.workspace_premium_outlined,
          label: app.t('الباقات', 'Packages'),
          body: const AdminPackagesTab(),
          fab: false,
          onFab: null,
        ),
      (
        icon: Icons.priority_high_rounded,
        label: app.t('استعجال', 'Urgent'),
        body: const AdminUrgentTab(),
        fab: false,
        onFab: null,
      ),
      if (perms.isSuperAdmin)
        (
          icon: Icons.campaign_rounded,
          label: app.t('المحتوى', 'Content'),
          body: const AdminContentTab(),
          fab: false,
          onFab: null,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AdminPermissions>(
      stream: AdminPermissions.watchCurrent(),
      builder: (context, permSnap) {
        final perms = permSnap.data ?? const AdminPermissions(role: 'super');
        final sections = _sections(perms);
        final safeTab = _tab.clamp(0, sections.length - 1);
        final current = sections[safeTab];

        return CyberScaffold(
          scaffoldKey: _scaffoldKey,
          drawer: AppDrawer(
            isAdmin: true,
            selectedIndex: safeTab,
            adminItems: sections.map((s) => (icon: s.icon, label: s.label)).toList(),
            onSelect: (i) => setState(() => _tab = i),
            onOpenSettings: () => Navigator.push(context, _slideRoute(const AdminSettingsScreen())),
          ),
          appBar: CyberAppBar(
            title: current.label,
            onMenu: () => _scaffoldKey.currentState?.openDrawer(),
            trailing: safeTab == 0
                ? StreamBuilder<int>(
                    stream: AdminRequestService.instance.watchNewCount(),
                    builder: (context, snap) {
                      final n = snap.data ?? 0;
                      if (n == 0) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: kRed,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$n',
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  )
                : null,
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  if (safeTab == 0) const _AdminStatsRow(),
                  Expanded(child: current.body),
                ],
              ),
              if (current.fab && current.onFab != null)
                Positioned(
                  left: 20,
                  bottom: 20,
                  child: FloatingActionButton(
                    backgroundColor: kNeonPurple,
                    onPressed: current.onFab,
                    child: Icon(
                      safeTab == 0 ? Icons.person_add_rounded : Icons.add_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _addStudent(BuildContext context) {
    final name = TextEditingController();
    final email = TextEditingController();
    final pass = TextEditingController();
    final uni = TextEditingController();
    final major = TextEditingController();
    final score = TextEditingController();
    bool loading = false;
    showDialog(context: context, builder: (_) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
      backgroundColor: kDarkCard,
      title: Text(app.t('إضافة طالب جديد', 'Add New Student'), style: GoogleFonts.cairo(fontWeight: FontWeight.w700, fontSize: 16, color: kTextPrimary)),
      content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          app.t(
            'يمكن للطالب التقديم على أكثر من جامعة من التطبيق. الحقول أدناه اختيارية لتقديم أولي.',
            'Students can apply to multiple universities in the app. Fields below are optional for an initial application.',
          ),
          style: GoogleFonts.cairo(fontSize: 11, color: kTextSecondary),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 12),
        _f(name, app.t('الاسم الكامل', 'Full Name'), Icons.person_outline),
        _f(email, app.t('الإيميل', 'Email'), Icons.email_outlined, type: TextInputType.emailAddress),
        _f(pass, app.t('كلمة المرور', 'Password'), Icons.lock_outline, obscure: true),
        _f(uni, app.t('جامعة أولية (اختياري)', 'First university (optional)'), Icons.school_outlined),
        _f(major, app.t('التخصص (اختياري)', 'Major (optional)'), Icons.book_outlined),
        _f(score, app.t('مجموع الثانوية %', 'High school score %'), Icons.grade_outlined, type: TextInputType.number),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo())),
        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kGold, elevation: 0),
          onPressed: loading ? null : () async {
            if (name.text.isEmpty || email.text.isEmpty || pass.text.isEmpty) return;
            setS(() => loading = true);
            try {
              final trimmedEmail = email.text.trim();
              if (await AuthService.instance.isEmailTakenByOther(trimmedEmail, '__new__')) {
                if (ctx.mounted) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    SnackBar(
                      content: Text(
                        app.t('هذا الإيميل مسجّل مسبقاً', 'This email is already registered'),
                        style: GoogleFonts.cairo(),
                      ),
                      backgroundColor: kRed,
                    ),
                  );
                }
                setS(() => loading = false);
                return;
              }
              await AdminCreateStudentService.instance.createStudent(
                fullName: name.text.trim(),
                email: trimmedEmail,
                password: pass.text.trim(),
                highSchoolScore: int.tryParse(score.text.trim()),
                universityName: uni.text.trim().isEmpty ? null : uni.text.trim(),
                major: major.text.trim().isEmpty ? null : major.text.trim(),
              );
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      app.t('تم إضافة الطالب', 'Student added'),
                      style: GoogleFonts.cairo(),
                    ),
                    backgroundColor: kGreen,
                  ),
                );
              }
            } catch (e) {
              setS(() => loading = false);
              if (ctx.mounted) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(
                    content: Text(AuthService.userMessage(e), style: GoogleFonts.cairo()),
                    backgroundColor: kRed,
                  ),
                );
              }
            }
          },
          child: loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: kNavy, strokeWidth: 2))
              : Text(app.t('إضافة', 'Add'), style: GoogleFonts.cairo(color: kNavy, fontWeight: FontWeight.w700))),
      ],
    )));
  }

  void _addUni(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddUniversityScreen()),
    );
  }

  Widget _f(TextEditingController ctrl, String hint, IconData icon, {TextInputType? type, bool obscure = false, int maxLines = 1}) {
    return Padding(padding: const EdgeInsets.only(bottom: 8), child: TextField(controller: ctrl, keyboardType: type,
      obscureText: obscure, maxLines: maxLines, textAlign: TextAlign.start,
      decoration: InputDecoration(hintText: hint, hintStyle: GoogleFonts.cairo(fontSize: 13),
        prefixIcon: Icon(icon, size: 18, color: kNavy),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), contentPadding: const EdgeInsets.all(12))));
  }
}

class _AdminStatsRow extends StatelessWidget {
  const _AdminStatsRow();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('applications').snapshots(),
      builder: (context, appSnap) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('documents')
              .where('status', isEqualTo: 'missing')
              .snapshots(),
          builder: (context, docSnap) {
            final apps = appSnap.data?.docs ?? [];
            final total = apps.length;
            final accepted = apps.where((d) => (d.data() as Map)['status'] == 'accepted').length;
            final pending = apps.where((d) {
              final s = (d.data() as Map)['status'];
              return s == 'pending' || s == 'reviewing';
            }).length;
            final missingDocs = docSnap.data?.docs.length ?? 0;
            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  _stat(Icons.people, '$total', app.t('طلاب', 'Students')),
                  _stat(Icons.check_circle, '$accepted', app.t('مقبول', 'Accepted')),
                  _stat(Icons.hourglass_empty, '$pending', app.t('انتظار', 'Pending')),
                  _stat(Icons.folder_off, '$missingDocs', app.t('ناقص', 'Missing')),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _stat(IconData icon, String v, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: kDarkCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kDarkBorder),
        ),
        child: Column(
          children: [
            Icon(icon, color: kGold, size: 20),
            Text(v, style: GoogleFonts.cairo(color: kTextPrimary, fontWeight: FontWeight.w800)),
            Text(label, style: GoogleFonts.cairo(fontSize: 10, color: kTextSecondary)),
          ],
        ),
      ),
    );
  }
}

// ==================== ADMIN URGENT TAB ====================
class AdminUrgentTab extends StatefulWidget {
  const AdminUrgentTab({super.key});

  @override
  State<AdminUrgentTab> createState() => _AdminUrgentTabState();
}

class _AdminUrgentTabState extends State<AdminUrgentTab> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: UrgentService.instance.watchPendingForAdmin(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kNavy, strokeWidth: 2));
        }
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: kRed, size: 48),
                const SizedBox(height: 16),
                Text(
                  app.t('فشل تحميل طلبات الاستعجال', 'Failed to load urgent requests'),
                  style: GoogleFonts.cairo(color: kTextSecondary),
                ),
                const SizedBox(height: 8),
                Text(
                  snap.error.toString(),
                  style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => setState(() {}),
                  icon: const Icon(Icons.refresh, color: kNavy),
                  label: Text(
                    app.t('إعادة المحاولة', 'Retry'),
                    style: GoogleFonts.cairo(color: kNavy),
                  ),
                  style: ElevatedButton.styleFrom(backgroundColor: kGold),
                ),
              ],
            ),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return Center(
            child: Text(
              app.t('لا توجد طلبات استعجال', 'No urgent requests'),
              style: GoogleFonts.cairo(color: kTextSecondary),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final doc = docs[i];
            final d = doc.data();
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kDarkCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kRed.withValues(alpha: 0.4)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d['studentName']?.toString() ?? '',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    d['message']?.toString() ?? '',
                    style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary, height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: kGreen),
                      onPressed: () async {
                        try {
                          await UrgentService.instance.markHandled(doc.id);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  app.t('تمت المعالجة', 'Marked as handled'),
                                  style: GoogleFonts.cairo(),
                                ),
                                backgroundColor: kGreen,
                              ),
                            );
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('$e', style: GoogleFonts.cairo()),
                                backgroundColor: kRed,
                              ),
                            );
                          }
                        }
                      },
                      child: Text(
                        app.t('تمت المعالجة', 'Mark handled'),
                        style: GoogleFonts.cairo(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

// ==================== ADMIN UNIS TAB ====================
class AdminUnisTab extends StatelessWidget {
  const AdminUnisTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('universities').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: kNavy, strokeWidth: 2));
        if (!snap.hasData || snap.data!.docs.isEmpty) return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.school_outlined, size: 48, color: Colors.grey),
          const SizedBox(height: 12),
          Text(app.t('لا توجد جامعات', 'No universities'), style: GoogleFonts.cairo(color: Colors.grey, fontSize: 15)),
        ]));
        return ListView.builder(padding: const EdgeInsets.all(16), itemCount: snap.data!.docs.length, itemBuilder: (_, i) {
          final doc = snap.data!.docs[i];
          final data = doc.data() as Map<String, dynamic>;
          void openEdit() {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddUniversityScreen(universityId: doc.id),
              ),
            );
          }
          return Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: openEdit,
              borderRadius: BorderRadius.circular(14),
              child: Container(margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFEEF0F5))),
                child: Row(children: [
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: kRed, size: 20),
                    onPressed: () => showDialog(context: context, builder: (_) => AlertDialog(
                      title: Text(app.t('حذف الجامعة؟', 'Delete University?'), style: GoogleFonts.cairo()),
                      content: Text(app.t('هل أنت متأكد؟', 'Are you sure?'), style: GoogleFonts.cairo()),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: Text(app.t('إلغاء', 'Cancel'), style: GoogleFonts.cairo())),
                        ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: kRed),
                          onPressed: () { FirebaseFirestore.instance.collection('universities').doc(doc.id).delete(); Navigator.pop(context); },
                          child: Text(app.t('حذف', 'Delete'), style: GoogleFonts.cairo(color: Colors.white))),
                      ])),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: kNavy, size: 20),
                    onPressed: openEdit,
                    tooltip: app.t('تعديل', 'Edit'),
                  ),
                  Switch(value: data['active'] ?? true, activeColor: kGreen,
                    onChanged: (v) => FirebaseFirestore.instance.collection('universities').doc(doc.id).update({'active': v})),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(L10n.universityName(data), style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.w700, color: kNavy)),
                    Text('${L10n.universityCity(data)} — ${L10n.universityTypeLabel(data['type']?.toString())}', style: GoogleFonts.cairo(fontSize: 11, color: Colors.grey)),
                  ])),
                  const SizedBox(width: 8),
                  Text(data['emoji'] ?? '🏛️', style: const TextStyle(fontSize: 26)),
                ])),
            ),
          );
        });
      });
  }
}

// ==================== ADMIN CHAT TAB ====================
class AdminChatTab extends StatefulWidget {
  const AdminChatTab({super.key});
  @override
  State<AdminChatTab> createState() => _AdminChatTabState();
}

class _AdminChatTabState extends State<AdminChatTab> {
  final _msg = TextEditingController();
  final _scroll = ScrollController();
  String? _selectedThreadId;

  @override
  void dispose() {
    _msg.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _msg.text.trim();
    final threadId = _selectedThreadId;
    if (text.isEmpty || threadId == null) return;
    final toSend = text;
    _msg.clear();
    try {
      await ChatService.instance.sendAdminMessage(threadId: threadId, text: toSend);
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
    return Column(children: [
      Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: ChatService.instance.watchThreads(),
          builder: (context, threadsSnap) {
            final threads = threadsSnap.data?.docs ?? [];
            if (threads.isEmpty) {
              return Text(
                app.t('اختر طالباً من قائمة الطلاب لبدء محادثة', 'Select a student from the list to chat'),
                style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey),
              );
            }
            return DropdownButtonFormField<String>(
              value: _selectedThreadId,
              decoration: InputDecoration(
                labelText: app.t('محادثة الطالب', 'Student thread'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: threads.map((doc) {
                final data = doc.data();
                final label = data['studentName'] as String? ?? doc.id;
                return DropdownMenuItem(value: doc.id, child: Text(label, style: GoogleFonts.cairo(fontSize: 13)));
              }).toList(),
              onChanged: (v) => setState(() => _selectedThreadId = v),
            );
          },
        ),
      ),
      Expanded(child: _selectedThreadId == null
          ? Center(child: Text(app.t('اختر طالباً', 'Select a student'), style: GoogleFonts.cairo(color: Colors.grey)))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ChatService.instance.messagesForThread(_selectedThreadId!).snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator(color: kNavy, strokeWidth: 2));
          if (snap.data!.docs.isEmpty) return Center(child: Text(app.t('لا توجد رسائل', 'No messages'), style: GoogleFonts.cairo(color: Colors.grey)));
          return ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            itemCount: snap.data!.docs.length,
            itemBuilder: (_, i) {
              final m = snap.data!.docs[i].data();
              final isAdmin = m['senderType'] == 'admin';
              final time = m['timestamp'] is Timestamp
                  ? (m['timestamp'] as Timestamp).toDate()
                  : null;
              final timeStr = time != null
                  ? '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}'
                  : '';
              return Align(
                alignment: isAdmin ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                  child: Column(
                    crossAxisAlignment:
                        isAdmin ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      if (!isAdmin)
                        Text(
                          m['senderId']?.toString() ?? app.t('طالب', 'Student'),
                          style: GoogleFonts.cairo(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Colors.grey,
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: isAdmin ? kNavy : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: isAdmin ? null : Border.all(color: const Color(0xFFEEF0F5)),
                        ),
                        child: Text(
                          m['text'] ?? '',
                          style: GoogleFonts.cairo(
                            fontSize: 13,
                            color: isAdmin ? Colors.white : kNavy,
                          ),
                        ),
                      ),
                      if (timeStr.isNotEmpty)
                        Text(
                          timeStr,
                          style: GoogleFonts.cairo(fontSize: 10, color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        })),
      Container(padding: const EdgeInsets.all(12), color: Colors.white, child: Row(children: [
        GestureDetector(onTap: _send, child: Container(width: 42, height: 42,
          decoration: BoxDecoration(color: kNavy, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.send_rounded, color: kGold, size: 18))),
        const SizedBox(width: 10),
        Expanded(child: TextField(controller: _msg, textAlign: TextAlign.start, style: GoogleFonts.cairo(fontSize: 13),
          onSubmitted: (_) => _send(),
          decoration: InputDecoration(hintText: app.t('رد على الطالب...', 'Reply to student...'),
            hintStyle: GoogleFonts.cairo(color: Colors.grey, fontSize: 13),
            filled: true, fillColor: kGray,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)))),
      ])),
    ]);
  }
}

// ==================== ROUTE HELPERS ====================
PageRoute _slideRoute(Widget page) => PageRouteBuilder(
  pageBuilder: (_, __, ___) => page,
  transitionsBuilder: (_, anim, __, child) => SlideTransition(
    position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
    child: child),
  transitionDuration: const Duration(milliseconds: 400));
