import 'package:flutter/material.dart';

import '../../core/l10n/app_locale.dart';
import '../../core/navigation/app_page_route.dart';
import '../../services/push_notification_service.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/cyber_ui.dart';
import '../chat/chat_screen.dart';
import '../universities/universities_screen.dart';
import '../universities/university_types_hub_screen.dart';
import '../packages/packages_screen.dart';
import '../marketing/services_screen.dart';
import '../marketing/inquiry_form_screen.dart';
import '../marketing/blog_screen.dart';
import '../office/office_hub_screen.dart';
import '../office/eligibility_screen.dart';
import '../documents/documents_screen.dart';
import '../payments/payments_screen.dart';
import 'student_home_screen.dart';
import 'my_applications_tab.dart';
import 'more_screen.dart';
import 'settings_screen.dart';
import 'application_track_screen.dart';

class MainScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const MainScreen({super.key, required this.userData});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _index = 0;
  String? _pendingUniSearch;
  String? _pendingUniFilter;
  late List<AnimationController> _iconCtrls;
  late final VoidCallback _onAppChanged;

  @override
  void initState() {
    super.initState();
    _iconCtrls = List.generate(
      5,
      (i) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 250),
      ),
    );
    _iconCtrls[0].forward();
    _onAppChanged = () {
      if (mounted) setState(() {});
    };
    app.addListener(_onAppChanged);
    PushNotificationService.instance.startApplicationWatch();
  }

  @override
  void dispose() {
    PushNotificationService.instance.reset();
    app.removeListener(_onAppChanged);
    for (var c in _iconCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _onTab(int i) {
    _iconCtrls[_index].reverse();
    setState(() => _index = i);
    _iconCtrls[i].forward();
  }

  final _scaffoldKey = GlobalKey<ScaffoldState>();

  void _onDrawerSelect(int drawerIndex) {
    switch (drawerIndex) {
      case 0:
        _onTab(0);
        break;
      case 1:
        Navigator.push(
          context,
          appSlideRoute(ApplicationTrackScreen(userData: widget.userData)),
        );
        break;
      case 2:
        _onTab(1);
        break;
      case 3:
        Navigator.push(
          context,
          appSlideRoute(DocumentsScreen(userData: widget.userData)),
        );
        break;
      case 4:
        Navigator.push(context, appSlideRoute(const PaymentsScreen()));
        break;
      case 5:
        _onTab(3);
        break;
      case 6:
        Navigator.push(context, appSlideRoute(const OfficeHubScreen()));
        break;
      case 7:
        Navigator.push(
          context,
          appSlideRoute(EligibilityScreen(userData: widget.userData)),
        );
        break;
      case 8:
        openPackagesScreen(
          context,
          studentName: widget.userData['name']?.toString(),
          onOpenChat: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
            _onTab(3);
          },
          onBrowseUniversities: () {
            if (Navigator.canPop(context)) Navigator.pop(context);
            _onTab(1);
          },
        );
        break;
      case 9:
        Navigator.push(context, appSlideRoute(const ServicesScreen()));
        break;
      case 10:
        Navigator.push(
          context,
          appSlideRoute(InquiryFormScreen(userData: widget.userData)),
        );
        break;
      case 11:
        Navigator.push(context, appSlideRoute(const SettingsScreen()));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      StudentHomeScreen(
        userData: widget.userData,
        onOpenDrawer: () => _scaffoldKey.currentState?.openDrawer(),
        onBrowseUniversities: () => _onTab(1),
        onOpenPackages: () {
          openPackagesScreen(
            context,
            studentName: widget.userData['name']?.toString(),
            onOpenChat: () {
              _onTab(3);
            },
            onBrowseUniversities: () {
              _onTab(1);
            },
          );
        },
        onOpenServices: () {
          Navigator.push(context, appSlideRoute(const ServicesScreen()));
        },
        onOpenInquiry: () {
          Navigator.push(
            context,
            appSlideRoute(InquiryFormScreen(userData: widget.userData)),
          );
        },
        onOpenBlog: () {
          Navigator.push(context, appSlideRoute(const BlogScreen()));
        },
        onOpenSettings: () {
          Navigator.push(context, appSlideRoute(const SettingsScreen()));
        },
      ),
      UniversitiesScreen(
        key: ValueKey('unis-$_pendingUniSearch-$_pendingUniFilter'),
        userData: widget.userData,
      ),
      MyApplicationsTab(userData: widget.userData),
      const ChatScreen(),
      MoreScreen(userData: widget.userData),
    ];

    final titles = [
      app.t('الرئيسية', 'Home'),
      app.t('دليل الجامعات', 'Universities'),
      app.t('تقديماتي', 'My Applications'),
      app.t('الشات', 'Chat'),
      app.t('المزيد', 'More'),
    ];

    final showAppBar = _index != 0;
    final navItems = [
      CyberNavItem(icon: Icons.home_rounded, label: app.t('الرئيسية', 'Home')),
      CyberNavItem(icon: Icons.school_rounded, label: app.t('جامعات', 'Unis')),
      CyberNavItem(
        icon: Icons.assignment_rounded,
        label: app.t('تقديماتي', 'Apps'),
      ),
      CyberNavItem(icon: Icons.chat_rounded, label: app.t('شات', 'Chat')),
      CyberNavItem(
        icon: Icons.grid_view_rounded,
        label: app.t('المزيد', 'More'),
      ),
    ];

    return CyberScaffold(
      scaffoldKey: _scaffoldKey,
      drawer: AppDrawer(
        isAdmin: false,
        selectedIndex: _index,
        userName: widget.userData['name']?.toString(),
        userEmail: widget.userData['email']?.toString(),
        userData: widget.userData,
        onSelect: _onDrawerSelect,
        onOpenSettings: () =>
            Navigator.push(context, appSlideRoute(const SettingsScreen())),
      ),
      appBar: showAppBar
          ? CyberAppBar(
              title: titles[_index],
              onMenu: () => _scaffoldKey.currentState?.openDrawer(),
            )
          : null,
      navIndex: _index,
      onNavTap: _onTab,
      navItems: navItems,
      body: IndexedStack(index: _index, children: screens),
    );
  }
}
