import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:status_saver_app/views/screens/splash_screen.dart' show SplashScreen;
import 'providers/status_provider.dart';
import 'providers/theme_provider.dart';
import 'views/screens/onboarding_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<bool> checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('seenOnboarding') ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StatusProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), // for Dark and Light Theme
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'WhatsMyApp Status Saver',
            theme: themeProvider.isDarkMode
                ? ThemeData.dark(useMaterial3: true)
                : ThemeData(
              colorSchemeSeed: Colors.green,
              useMaterial3: true,
            ),
            home: FutureBuilder<bool>(
              future: checkFirstLaunch(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                return snapshot.data == false
                    ? const OnboardingScreen()
                    : const SplashScreen();
              },
            ),
          );
        },
      ),
    );
  }
}
