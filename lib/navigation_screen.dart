// navigation_screen.dart
import 'package:flutter/material.dart';
import 'package:todo/presentation/screens/home_screen.dart';
import 'package:todo/presentation/screens/space_list_screen.dart';
import 'package:todo/presentation/screens/all_work_screen.dart';
import 'package:todo/presentation/screens/notification_screen.dart';
import 'package:todo/presentation/screens/screen/space_detail_screen.dart';

import 'generated/app_localizations.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key});

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  int _selectedIndex = 0;

  // GlobalKey cho mỗi Navigator con
  final List<GlobalKey<NavigatorState>> _navigatorKeys = List.generate(
    4,
    (_) => GlobalKey<NavigatorState>(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // ignore: deprecated_member_use
    return WillPopScope(
      onWillPop: () async {
        final NavigatorState currentNavigator =
            _navigatorKeys[_selectedIndex].currentState!;
        if (currentNavigator.canPop()) {
          currentNavigator.pop();
          return false; // đã pop navigator con, không thoát app
        }
        return true; // đang ở root tab, cho phép hệ thống xử lý
      },
      child: Scaffold(
        body: IndexedStack(
          index: _selectedIndex,
          children: [
            _buildTabNavigator(0, const HomeScreen(), 'home'),
            _buildTabNavigator(1, const ProjectListScreen(), 'space'),
            _buildTabNavigator(2, const AllWorkScreen(), 'all_work'),
            _buildTabNavigator(3, const NotificationScreen(), 'notification'),
          ],
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 65,
            backgroundColor: Colors.grey.shade100,
            indicatorColor: Colors.blue.shade100,
            elevation: 4,
            iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((
              Set<WidgetState> states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return const IconThemeData(color: Colors.blue);
              }
              return const IconThemeData(color: Colors.grey);
            }),
            labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((
              Set<WidgetState> states,
            ) {
              const TextStyle baseStyle = TextStyle(fontSize: 12);
              if (states.contains(WidgetState.selected)) {
                return baseStyle.copyWith(color: Colors.blue);
              }
              return baseStyle.copyWith(color: Colors.grey);
            }),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int newIndex) {
              setState(() {
                _selectedIndex = newIndex;
              });
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: l10n.nav_home,
              ),
              NavigationDestination(
                icon: const Icon(Icons.task_sharp),
                label: l10n.nav_workspaces,
              ),
              NavigationDestination(
                icon: const Icon(Icons.checklist_rtl),
                label: l10n.nav_all_work,
              ),
              NavigationDestination(
                icon: const Icon(Icons.notifications_none),
                selectedIcon: const Icon(Icons.notifications),
                label: l10n.nav_notification,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabNavigator(int index, Widget child, String tabRootRoute) {
    return Navigator(
      key: _navigatorKeys[index],
      initialRoute: tabRootRoute,
      onGenerateRoute: (settings) {
        Widget page = child;

        // Routes nội bộ tab
        if (settings.name == '$tabRootRoute/detail') {
          final args = settings.arguments as Map<String, dynamic>?;
          page = SpaceDetailScreen(
            spaceUuid: args?['spaceUuid'],
            projectKey: args?['key'],
            projectTitle: args?['title'],
          );
        }

        return MaterialPageRoute(builder: (_) => page);
      },
    );
  }
}
