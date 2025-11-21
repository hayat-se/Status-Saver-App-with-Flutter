import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  Future<bool> _requestPermission() async {
    var status = await Permission.manageExternalStorage.status;

    if (status.isDenied) {
      status = await Permission.manageExternalStorage.request();
    }

    return status.isGranted;
  }

  void _showPermissionError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Please allow storage permission to continue."),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      // Page 1 - Welcome
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.waving_hand, size: 100, color: Colors.green),
          SizedBox(height: 20),
          Text(
            "Welcome!",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "Statuses are kept for 14 days and then automatically cleared.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),

      // Page 2 - Permission
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.folder_open, size: 100, color: Colors.blue),
          SizedBox(height: 20),
          Text(
            "Storage Permission",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "We need access to your storage to show and save statuses.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),

      // Page 3 - Ready
      Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.check_circle, size: 100, color: Colors.green),
          SizedBox(height: 20),
          Text(
            "All Set!",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              "You're ready to start using the app.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                physics: _currentPage == 1
                    ? const NeverScrollableScrollPhysics() // Block swiping on Permission page
                    : null,
                onPageChanged: (index) async {
                  // Stop user from going past permission page if not granted
                  if (index == 2) {
                    final granted = await _requestPermission();
                    if (!granted) {
                      _showPermissionError();
                      _controller.jumpToPage(1); // stay on Permission page
                      return;
                    }
                  }
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) => pages[index],
              ),
            ),

            // Dots Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.all(4),
                  width: _currentPage == index ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? Colors.green
                        : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Buttons
            if (_currentPage == 1)
              ElevatedButton(
                onPressed: () async {
                  final granted = await _requestPermission();
                  if (granted) {
                    setState(() {
                      _currentPage = 2;
                      _controller.jumpToPage(2);
                    });
                  } else {
                    _showPermissionError();
                  }
                },
                child: const Text("Grant Permission"),
              )
            else if (_currentPage == 2)
              ElevatedButton(
                onPressed: _completeOnboarding,
                child: const Text("Get Started"),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
