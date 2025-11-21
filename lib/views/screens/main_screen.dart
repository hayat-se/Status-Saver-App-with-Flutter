import 'package:flutter/material.dart';
import './saved_screen.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../../providers/theme_provider.dart';
import './settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late PersistentTabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: 0);
  }


  List<Widget> _buildScreens() {
    // for Homescreen StatusesScreen()
    return const [SavedScreen(), SettingsScreen()];
  }

  List<PersistentBottomNavBarItem> _navBarsItems(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final theme = Theme.of(context).bottomNavigationBarTheme;

    return [
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.bookmark),
        title: ("Saved"),
        activeColorPrimary:
            themeProvider.themeData.bottomNavigationBarTheme.selectedItemColor!,
        inactiveColorPrimary: themeProvider
            .themeData
            .bottomNavigationBarTheme
            .unselectedItemColor!,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(Icons.settings),
        title: ("Settings"),
        activeColorPrimary:
            themeProvider.themeData.bottomNavigationBarTheme.selectedItemColor!,
        inactiveColorPrimary: themeProvider
            .themeData
            .bottomNavigationBarTheme
            .unselectedItemColor!,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final height = screenSize.height;

    final themeProvider = Provider.of<ThemeProvider>(context);

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return PersistentTabView(
          context,
          controller: _controller,
          screens: _buildScreens(),
          items: _navBarsItems(context),
          backgroundColor:
              themeProvider.themeData.bottomNavigationBarTheme.backgroundColor!,
          navBarStyle: NavBarStyle.style9, // Can change style
          navBarHeight: height * 0.07,
        );
      },
    );
  }
}
