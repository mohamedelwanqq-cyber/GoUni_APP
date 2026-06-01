import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/utils/date_format_util.dart';
import '../../services/content_service.dart';
import '../../services/user_notification_service.dart';
import '../../shared/widgets/cyber_ui.dart';
import '../../shared/widgets/design_system.dart';
import '../../shared/widgets/go_uni_app_bar.dart';

/// مركز المكتب: أخبار · مواعيد · أسئلة شائعة · إشعارات
class OfficeHubScreen extends StatefulWidget {
  const OfficeHubScreen({super.key});

  @override
  State<OfficeHubScreen> createState() => _OfficeHubScreenState();
}

class _OfficeHubScreenState extends State<OfficeHubScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kDarkBg,
      appBar: GoUniAppBar(
        title: app.t('مركز المكتب', 'Office center'),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: kGold,
          labelColor: kGold,
          unselectedLabelColor: Colors.white70,
          labelStyle: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.w700),
          isScrollable: true,
          tabs: [
            Tab(text: app.t('أخبار', 'News')),
            Tab(text: app.t('مواعيد', 'Events')),
            Tab(text: app.t('أسئلة', 'FAQ')),
            Tab(
              child: StreamBuilder<int>(
                stream: UserNotificationService.instance.watchUnreadCount(),
                builder: (context, snap) {
                  final n = snap.data ?? 0;
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (n > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 4),
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(color: kRed, borderRadius: BorderRadius.circular(8)),
                          child: Text('$n', style: const TextStyle(fontSize: 9, color: Colors.white)),
                        ),
                      Text(app.t('إشعارات', 'Alerts')),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: const [
          _AnnouncementsTab(),
          _EventsTab(),
          _FaqTab(),
          _NotificationsTab(),
        ],
      ),
    );
  }
}

class _AnnouncementsTab extends StatelessWidget {
  const _AnnouncementsTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ContentService.instance.watchAnnouncements(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        if (snap.hasError) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: app.t('تعذّر تحميل الأخبار', 'Failed to load news'),
            subtitle: snap.error.toString(),
          );
        }
        final docs = (snap.data?.docs ?? [])
            .where((d) => ContentService.isAnnouncementActive(d.data()))
            .toList();
        if (docs.isEmpty) {
          return AppEmptyState(
            icon: Icons.campaign_outlined,
            title: app.t('لا توجد أخبار حالياً', 'No news yet'),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data();
            final title = ContentService.instance.announcementTitle(d);
            final body = ContentService.instance.announcementBody(d);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title?.toString() ?? '',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary, fontSize: 15),
                  ),
                  if (body != null && body.toString().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      body.toString(),
                      style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary, height: 1.4),
                      textAlign: TextAlign.start,
                    ),
                  ],
                ],
              ),
            ),
            );
          },
        );
      },
    );
  }
}

class _EventsTab extends StatelessWidget {
  const _EventsTab();

  String _formatDate(dynamic ts) {
    if (ts is Timestamp) {
      return formatDateYMMMd(ts.toDate());
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ContentService.instance.watchEvents(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        if (snap.hasError) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: app.t('تعذّر تحميل المواعيد', 'Failed to load events'),
            subtitle: snap.error.toString(),
          );
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return AppEmptyState(
            icon: Icons.event_outlined,
            title: app.t('لا توجد مواعيد', 'No events scheduled'),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: docs.length,
          itemBuilder: (_, i) {
            final d = docs[i].data();
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ContentService.instance.eventTitle(d),
                          style: GoogleFonts.cairo(fontWeight: FontWeight.w800, color: kTextPrimary),
                        ),
                        if (d['descriptionAr'] != null || d['descriptionEn'] != null)
                          Text(
                            ContentService.instance.eventDescription(d),
                            style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                            textAlign: TextAlign.start,
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      const Icon(Icons.calendar_month, color: kGold),
                      Text(
                        _formatDate(d['eventDate']),
                        style: GoogleFonts.cairo(fontSize: 10, color: kGold, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            );
          },
        );
      },
    );
  }
}

class _FaqTab extends StatelessWidget {
  const _FaqTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ContentService.instance.watchFaq(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        if (snap.hasError) {
          return AppEmptyState(
            icon: Icons.error_outline,
            title: app.t('تعذّر تحميل الأسئلة', 'Failed to load FAQ'),
            subtitle: snap.error.toString(),
          );
        }
        final docs = snap.data?.docs ?? [];
        final items = docs.isEmpty
            ? ContentService.instance.defaultFaqItems().map((m) => {'questionAr': m['q_ar'], 'answerAr': m['a_ar'], 'questionEn': m['q_en'], 'answerEn': m['a_en']}).toList()
            : docs.map((d) => d.data()).toList();

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          itemBuilder: (_, i) {
            final d = items[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
              child: ExpansionTile(
                iconColor: kGold,
                collapsedIconColor: kTextSecondary,
                title: Text(
                  ContentService.instance.faqQuestion(d),
                  style: GoogleFonts.cairo(fontWeight: FontWeight.w700, color: kTextPrimary, fontSize: 14),
                  textAlign: TextAlign.start,
                ),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      ContentService.instance.faqAnswer(d),
                      style: GoogleFonts.cairo(fontSize: 13, color: kTextSecondary, height: 1.4),
                      textAlign: TextAlign.start,
                    ),
                  ),
                ],
              ),
            ),
            );
          },
        );
      },
    );
  }
}

class _NotificationsTab extends StatelessWidget {
  const _NotificationsTab();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: UserNotificationService.instance.watchForCurrentUser(),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: kGold));
        }
        final docs = snap.data?.docs ?? [];
        if (docs.isEmpty) {
          return AppEmptyState(
            icon: Icons.notifications_none_rounded,
            title: app.t('لا توجد إشعارات', 'No notifications'),
          );
        }
        return Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => UserNotificationService.instance.markAllRead(),
                child: Text(app.t('تعليم الكل كمقروء', 'Mark all read'), style: GoogleFonts.cairo(color: kGold)),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemCount: docs.length,
                itemBuilder: (_, i) {
                  final doc = docs[i];
                  final d = doc.data();
                  final read = d['read'] == true;
                  return GestureDetector(
                    onTap: () => UserNotificationService.instance.markRead(doc.id),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GlassCard(
                      child: ListTile(
                        leading: Icon(
                          read ? Icons.notifications_none : Icons.notifications_active,
                          color: read ? kTextSecondary : kGold,
                        ),
                        title: Text(
                          UserNotificationService.instance.title(d),
                          style: GoogleFonts.cairo(
                            fontWeight: read ? FontWeight.w600 : FontWeight.w800,
                            color: kTextPrimary,
                          ),
                          textAlign: TextAlign.start,
                        ),
                        subtitle: Text(
                          UserNotificationService.instance.body(d),
                          style: GoogleFonts.cairo(fontSize: 12, color: kTextSecondary),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
