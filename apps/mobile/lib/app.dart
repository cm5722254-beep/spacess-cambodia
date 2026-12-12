import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/auth_screen.dart';
import 'screens/home_feed_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/reels_screen.dart';
import 'screens/marketplace_screen.dart';
import 'screens/stream_watch_screen.dart';
import 'widgets/create_post_sheet.dart';
import 'widgets/media_image_view.dart';
import 'services/api_service.dart';
import 'services/language_service.dart';
import 'services/realtime_service.dart';
import 'services/theme_service.dart';
import 'utils/pwa_helper.dart';
import 'models/user_model.dart';
import 'widgets/liquid_glass.dart';

class SpacesApp extends StatelessWidget {
  const SpacesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ApiService().isDarkModeNotifier,
      builder: (context, _, __) {
        return ValueListenableBuilder<String>(
          valueListenable: LanguageService().languageNotifier,
          builder: (context, lang, _) {
            return CupertinoApp(
              title: 'Spaces Social Media Cambodia',
              debugShowCheckedModeBanner: false,
              theme: const CupertinoThemeData(
                brightness: Brightness.light,
                primaryColor: Color(0xFF2563EB),
                scaffoldBackgroundColor: Color(0xFFF4F6FB),
                barBackgroundColor: Color(0xFAFFFFFF),
                textTheme: CupertinoTextThemeData(
                  primaryColor: Color(0xFF0F172A),
                  navLargeTitleTextStyle: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              localizationsDelegates: const [
                GlobalCupertinoLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              supportedLocales: const [
                Locale('km', 'KH'),
                Locale('en', 'US'),
              ],
              home: const AdaptivePlatformShell(),
            );
          },
        );
      },
    );
  }
}

/// Adaptive Multi-Platform Shell:
/// - Native Android APK (!kIsWeb): Dedicated Native Mobile App UI
/// - Installed PWA or Mobile Web (< 640px): Mobile PWA Responsive UI
/// - iPad / Tablet Web (640px - 1039px): Tablet Split Rail UI
/// - Desktop / Laptop Website (>= 1040px): Full-Width 3-Column Social Media Website (like Facebook Web)
class AdaptivePlatformShell extends StatelessWidget {
  const AdaptivePlatformShell({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();

    return ValueListenableBuilder<UserModel?>(
      valueListenable: api.authNotifier,
      builder: (context, currentUser, _) {
        if (currentUser == null) {
          return const AuthScreen();
        }
        return const MainTabScreen();
      },
    );
  }
}

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  // Dock indices: 0=Home, 1=Reels, 2=Create, 3=Chats, 4=Profile, 5=Marketplace(web/tablet), 6=Live(web/tablet)
  int _currentIndex = 0;
  final List<GlobalKey<NavigatorState>> _navKeys = List.generate(
    6,
    (_) => GlobalKey<NavigatorState>(),
  );

  void _openCreateModal() async {
    ApiService().pauseAllVideos();
    final spaces = await ApiService().fetchSpaces();
    if (mounted) {
      showCupertinoModalPopup(
        context: context,
        builder: (context) => CreatePostSheet(
          spaces: spaces,
          onPostCreated: (_) {
            ApiService().activeTabIndexNotifier.value = 0;
            ApiService().pauseAllVideos();
            setState(() => _currentIndex = 0);
          },
        ),
      );
    }
  }

  int _toPageIndex(int dockIndex) {
    if (dockIndex == 0) return 0;
    if (dockIndex == 1) return 1;
    if (dockIndex == 3) return 2;
    if (dockIndex == 4) return 3;
    if (dockIndex == 5) return 4;
    if (dockIndex == 6) return 5;
    return 0;
  }

  void _selectDockIndex(int index) {
    if (index == 2) {
      _openCreateModal();
      return;
    }
    if (index == _currentIndex) {
      final activeNav = _navKeys[_toPageIndex(index)].currentState;
      activeNav?.popUntil((route) => route.isFirst);
    } else {
      ApiService().activeTabIndexNotifier.value = index;
      ApiService().pauseAllVideos();
      setState(() => _currentIndex = index);
    }
  }

  Widget _buildPagesStack(int pageIndex) {
    return IndexedStack(
      index: pageIndex,
      children: [
        CupertinoTabView(
          navigatorKey: _navKeys[0],
          builder: (_) => HomeFeedScreen(
            onNotificationTap: () {
              Navigator.of(context, rootNavigator: true).push(
                CupertinoPageRoute(builder: (_) => const NotificationsScreen()),
              );
            },
          ),
        ),
        CupertinoTabView(
          navigatorKey: _navKeys[1],
          builder: (_) => const ReelsScreen(),
        ),
        CupertinoTabView(
          navigatorKey: _navKeys[2],
          builder: (_) => const ChatScreen(),
        ),
        CupertinoTabView(
          navigatorKey: _navKeys[3],
          builder: (_) => const ProfileScreen(),
        ),
        CupertinoTabView(
          navigatorKey: _navKeys[4],
          builder: (_) => const MarketplaceScreen(),
        ),
        CupertinoTabView(
          navigatorKey: _navKeys[5],
          builder: (_) => const StreamWatchScreen(),
        ),
      ],
    );
  }

  Widget _buildToastOverlay(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: RealtimeService().latestToastNotifier,
      builder: (context, toast, _) {
        if (toast == null) return const SizedBox.shrink();
        final type = toast['type']?.toString() ?? 'NOTIFICATION';
        final title = toast['title']?.toString() ?? '';
        final body = toast['body']?.toString() ?? '';
        final icon = type == 'CHAT_MESSAGE'
            ? CupertinoIcons.chat_bubble_2_fill
            : type == 'ORDER_UPDATE'
                ? CupertinoIcons.bag_fill
                : CupertinoIcons.bell_fill;
        final accent = type == 'ORDER_UPDATE'
            ? const Color(0xFF10B981)
            : const Color(0xFF2563EB);

        return Positioned(
          top: MediaQuery.of(context).padding.top + 10,
          left: 16,
          right: 16,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: GestureDetector(
                onTap: () {
                  RealtimeService().latestToastNotifier.value = null;
                  if (type == 'CHAT_MESSAGE') {
                    _selectDockIndex(3);
                  }
                },
                child: LiquidGlassContainer(
                  borderRadius: 16,
                  elevated: true,
                  borderColor: accent.withValues(alpha: 0.35),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 17, color: accent),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryText,
                              ),
                            ),
                            if (body.isNotEmpty)
                              Text(
                                body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                              ),
                          ],
                        ),
                      ),
                      const Icon(CupertinoIcons.xmark_circle_fill, size: 16, color: CupertinoColors.systemGrey),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Desktop/Laptop Website Top Header + 3-Column Social Media Layout (Facebook Web style)
  Widget _buildDesktopWebShell(BuildContext context, int pageIndex) {
    final user = ApiService().currentUser;
    return ColoredBox(
      color: const Color(0xFFF0F2F5),
      child: Stack(
        children: [
          Column(
            children: [
              // Global Desktop Top Navigation Bar
              Container(
                height: 60,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
                  boxShadow: [
                    BoxShadow(color: Color(0x080F172A), blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    // Left Brand
                    GestureDetector(
                      onTap: () => _selectDockIndex(0),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: AppTheme.brandGradient,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(CupertinoIcons.circle_grid_hex_fill, color: Colors.white, size: 20),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Spaces Cambodia',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                              color: AppTheme.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    // Center Global Web Navigation Tabs
                    Row(
                      children: [
                        _webTopTab(0, CupertinoIcons.house_alt_fill, tr('ទំព័រដើម', 'Home')),
                        _webTopTab(1, CupertinoIcons.play_circle_fill, 'Reels'),
                        _webTopTab(5, CupertinoIcons.bag_fill, tr('ផ្សារ', 'Market')),
                        _webTopTab(6, CupertinoIcons.play_rectangle_fill, 'Live'),
                        _webTopTab(3, CupertinoIcons.chat_bubble_2_fill, tr('ការជជែក', 'Chats')),
                      ],
                    ),
                    const Spacer(),
                    // Right Quick Actions
                    Row(
                      children: [
                        LiquidGlassButton(
                          label: tr('បង្កើត', 'Create'),
                          icon: CupertinoIcons.add,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          borderRadius: 20,
                          onPressed: _openCreateModal,
                        ),
                        const SizedBox(width: 10),
                        _webCircleAction(
                          CupertinoIcons.bell_fill,
                          () => Navigator.of(context, rootNavigator: true).push(
                            CupertinoPageRoute(builder: (_) => const NotificationsScreen()),
                          ),
                        ),
                        const SizedBox(width: 10),
                        GestureDetector(
                          onTap: () => _selectDockIndex(4),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _currentIndex == 4 ? AppTheme.accentBlue : const Color(0xFFE2E8F0),
                                width: 2,
                              ),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: MediaImageView(
                                url: user?.avatar ?? '/default_avatar.svg',
                                width: 34,
                                height: 34,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // 3-Column Desktop Social Body
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Sidebar Navigation
                    SizedBox(
                      width: 260,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 18, 12, 24),
                        children: [
                          GestureDetector(
                            onTap: () => _selectDockIndex(4),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(20),
                                    child: MediaImageView(
                                      url: user?.avatar ?? '/default_avatar.svg',
                                      width: 40,
                                      height: 40,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user?.name ?? 'User',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.primaryText),
                                        ),
                                        Text(
                                          '@${user?.username ?? 'spaces'}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12, color: AppTheme.secondaryText),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _webSidebarItem(0, CupertinoIcons.house_alt_fill, tr('ទំព័រដើម (Feed)', 'Home Feed')),
                          _webSidebarItem(1, CupertinoIcons.play_circle_fill, tr('វីដេអូ Reels', 'Reels')),
                          _webSidebarItem(5, CupertinoIcons.bag_fill, tr('ផ្សារទំនិញ (Market)', 'Marketplace')),
                          _webSidebarItem(6, CupertinoIcons.play_rectangle_fill, tr('ការផ្សាយផ្ទាល់ (Live)', 'Live Streams')),
                          _webSidebarItem(3, CupertinoIcons.chat_bubble_2_fill, tr('ការជជែក (Chats)', 'Chats')),
                          _webSidebarItem(4, CupertinoIcons.person_crop_circle_fill, tr('គណនីផ្ទាល់ខ្លួន', 'Profile')),
                        ],
                      ),
                    ),
                    // Center Main Content Column
                    Expanded(
                      child: Center(
                        child: Container(
                          constraints: const BoxConstraints(maxWidth: 680),
                          decoration: const BoxDecoration(
                            border: Border.symmetric(
                              vertical: BorderSide(color: Color(0xFFE2E8F0), width: 0.7),
                            ),
                          ),
                          child: _buildPagesStack(pageIndex),
                        ),
                      ),
                    ),
                    // Right Sidebar Shortcuts
                    SizedBox(
                      width: 260,
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(12, 18, 16, 24),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tr('សកម្មភាពរហ័ស', 'Quick Actions'),
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primaryText),
                                ),
                                const SizedBox(height: 12),
                                LiquidGlassButton(
                                  label: tr('បង្ហោះការផ្សាយថ្មី', 'Create New Post'),
                                  icon: CupertinoIcons.square_pencil,
                                  expand: true,
                                  onPressed: _openCreateModal,
                                ),
                                const SizedBox(height: 10),
                                LiquidGlassButton(
                                  label: tr('ចូលផ្សារទំនិញ KHQR', 'Open Marketplace'),
                                  icon: CupertinoIcons.bag_fill,
                                  variant: LiquidButtonVariant.neutral,
                                  expand: true,
                                  onPressed: () => _selectDockIndex(5),
                                ),
                                const SizedBox(height: 10),
                                LiquidGlassButton(
                                  label: tr('មើលការជូនដំណឹង', 'Notifications'),
                                  icon: CupertinoIcons.bell_fill,
                                  variant: LiquidButtonVariant.subtle,
                                  expand: true,
                                  onPressed: () => Navigator.of(context, rootNavigator: true).push(
                                    CupertinoPageRoute(builder: (_) => const NotificationsScreen()),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _buildToastOverlay(context),
        ],
      ),
    );
  }

  /// Tablet / iPad 2-Column Layout with Left Rail
  Widget _buildTabletWebShell(BuildContext context, int pageIndex) {
    return ColoredBox(
      color: const Color(0xFFF0F2F5),
      child: Stack(
        children: [
          Row(
            children: [
              Container(
                width: 82,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(right: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: AppTheme.brandGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(CupertinoIcons.circle_grid_hex_fill, color: Colors.white, size: 22),
                    ),
                    const SizedBox(height: 22),
                    _railItem(0, CupertinoIcons.house_alt, CupertinoIcons.house_alt_fill, tr('ដើម', 'Home')),
                    _railItem(1, CupertinoIcons.play_circle, CupertinoIcons.play_circle_fill, 'Reels'),
                    _railItem(5, CupertinoIcons.bag, CupertinoIcons.bag_fill, tr('ផ្សារ', 'Shop')),
                    _railItem(3, CupertinoIcons.chat_bubble_2, CupertinoIcons.chat_bubble_2_fill, tr('ឆាត', 'Chat')),
                    _railItem(4, CupertinoIcons.person_crop_circle, CupertinoIcons.person_crop_circle_fill, tr('គណនី', 'Me')),
                    const Spacer(),
                    GestureDetector(
                      onTap: _openCreateModal,
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: AppTheme.brandGradient,
                        ),
                        child: const Icon(CupertinoIcons.add, color: Colors.white, size: 24),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: _buildPagesStack(pageIndex),
                  ),
                ),
              ),
            ],
          ),
          _buildToastOverlay(context),
        ],
      ),
    );
  }

  /// Mobile PWA & Native Android APK Layout
  Widget _buildMobileAppShell(BuildContext context, int pageIndex) {
    final dockItems = [
      LiquidGlassDockItem(
        icon: CupertinoIcons.house_alt,
        activeIcon: CupertinoIcons.house_alt_fill,
        label: tr('ទំព័រដើម', 'Home'),
      ),
      LiquidGlassDockItem(
        icon: CupertinoIcons.play_circle,
        activeIcon: CupertinoIcons.play_circle_fill,
        label: 'Reels',
      ),
      LiquidGlassDockItem(
        icon: CupertinoIcons.add,
        activeIcon: CupertinoIcons.add,
        label: tr('បង្កើត', 'Create'),
        isCreateButton: true,
      ),
      LiquidGlassDockItem(
        icon: CupertinoIcons.chat_bubble_2,
        activeIcon: CupertinoIcons.chat_bubble_2_fill,
        label: tr('ការជជែក', 'Chats'),
      ),
      LiquidGlassDockItem(
        icon: CupertinoIcons.person_crop_circle,
        activeIcon: CupertinoIcons.person_crop_circle_fill,
        label: tr('គណនី', 'Profile'),
      ),
    ];

    return LiquidGlassAmbientBackground(
      child: Stack(
        children: [
          Positioned.fill(
            child: _buildPagesStack(pageIndex),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: LiquidGlassDockBar(
              currentIndex: _currentIndex > 4 ? 0 : _currentIndex,
              items: dockItems,
              onTap: _selectDockIndex,
            ),
          ),
          _buildToastOverlay(context),
        ],
      ),
    );
  }

  Widget _webTopTab(int index, IconData icon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => _selectDockIndex(index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.accentBlue.withValues(alpha: 0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: active ? AppTheme.accentBlue : AppTheme.secondaryText),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                color: active ? AppTheme.accentBlue : AppTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _webCircleAction(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFFF1F5F9),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 17, color: AppTheme.primaryText),
      ),
    );
  }

  Widget _webSidebarItem(int index, IconData icon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => _selectDockIndex(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: active ? Border.all(color: const Color(0xFFE2E8F0)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: active ? AppTheme.accentBlue : AppTheme.secondaryText),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  color: active ? AppTheme.primaryText : AppTheme.secondaryText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _railItem(int index, IconData icon, IconData activeIcon, String label) {
    final active = _currentIndex == index;
    return GestureDetector(
      onTap: () => _selectDockIndex(index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: active ? AppTheme.accentBlue.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(active ? activeIcon : icon, size: 22, color: active ? AppTheme.accentBlue : AppTheme.secondaryText),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                color: active ? AppTheme.accentBlue : AppTheme.secondaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageIndex = _toPageIndex(_currentIndex);
    final width = MediaQuery.of(context).size.width;
    final isInstalledPwa = kIsWeb && PwaHelper.isStandalone();

    // 1) Native Android APK OR Installed PWA OR Narrow Mobile Browser
    if (!kIsWeb || isInstalledPwa || width < 640) {
      return _buildMobileAppShell(context, pageIndex);
    }

    // 2) iPad / Tablet Web Browser
    if (width < 1040) {
      return _buildTabletWebShell(context, pageIndex);
    }

    // 3) Full Desktop / Laptop Social Media Website
    return _buildDesktopWebShell(context, pageIndex);
  }
}
