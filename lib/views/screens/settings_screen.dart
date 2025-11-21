import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../providers/status_provider.dart';
import '../../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showDeveloperSheet(BuildContext context, ThemeProvider themeProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: themeProvider.themeData.scaffoldBackgroundColor,
      // dynamic background
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Developer Information",
                style: themeProvider.themeData.textTheme.titleLarge!.copyWith(
                  color: themeProvider.themeData.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(
                  Icons.person,
                  color: themeProvider.themeData.colorScheme.onSurface,
                ),
                title: Text(
                  "Developer Name",
                  style: themeProvider.themeData.textTheme.bodyLarge,
                ),
                subtitle: Text(
                  "Mutahir",
                  style: themeProvider.themeData.textTheme.titleSmall,
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.school,
                  color: themeProvider.themeData.colorScheme.onSurface,
                ),
                title: Text(
                  "University",
                  style: themeProvider.themeData.textTheme.bodyLarge,
                ),
                subtitle: Text(
                  "Comsats University",
                  style: themeProvider.themeData.textTheme.titleSmall,
                ),
              ),
              ListTile(
                leading: Icon(
                  Icons.book,
                  color: themeProvider.themeData.colorScheme.onSurface,
                ),
                title: Text(
                  "Semester",
                  style: themeProvider.themeData.textTheme.bodyLarge,
                ),
                subtitle: Text(
                  "6th",
                  style: themeProvider.themeData.textTheme.titleSmall,
                ),
              ),
              Divider(color: themeProvider.themeData.dividerColor),
              Text(
                "App Details",
                style: themeProvider.themeData.textTheme.titleMedium!.copyWith(
                  color: themeProvider.themeData.colorScheme.onBackground,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "This Status Saver app helps users save WhatsApp & WhatsApp Business statuses "
                "easily. Built with Flutter and Provider for efficient state management.",
                style: themeProvider.themeData.textTheme.titleSmall,
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> shareLink() async {
    final app_url =
        "https://drive.google.com/drive/folders/17H3bNwJOKFWjqjf767dhtV3Gk1riJ3fx?usp=sharing";
    try {
      await Share.share(
        "Check this out: $app_url",
        subject: "Cool Status Saver App", // optional (shows as email subject)
      );
    } catch (e) {
      debugPrint("Error sharing link: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<StatusProvider>();
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Settings",
          style: themeProvider.themeData.appBarTheme.titleTextStyle,
        ),
        backgroundColor: themeProvider.themeData.appBarTheme.backgroundColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                        "Use WhatsApp Business",
                        style: themeProvider.themeData.textTheme.bodyLarge,
                      ),
                      value: p.useBusiness,
                      onChanged: (v) =>
                          context.read<StatusProvider>().useBusiness = v,
                      inactiveThumbColor: themeProvider
                          .themeData
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                    ),
                    SwitchListTile(
                      title: Text(
                        "Dark Mode",
                        style: themeProvider.themeData.textTheme.bodyLarge,
                      ),
                      value: themeProvider.isDarkMode,
                      onChanged: (val) => themeProvider.toggleTheme(),
                      inactiveThumbColor: themeProvider
                          .themeData
                          .colorScheme
                          .onSurface
                          .withOpacity(0.5),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text("Share App"),
                  subtitle: Text("Share this app with your friends"),
                  trailing: Icon(Icons.share),
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) {
                        return Container(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Center(
                                child: Image.asset(
                                  "assets/images/share_pic.png",
                                  height: 200,
                                ),
                              ),
                              SizedBox(height: 20),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  "Love saving statuses? \nShare our app & get 14 days of Pro version – absolutely FREE!",
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: themeProvider
                                        .themeData
                                        .colorScheme
                                        .onSurface,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              SizedBox(height: 20),
                              GestureDetector(
                                onTap: shareLink,
                                child: Container(
                                  height:
                                      MediaQuery.of(context).size.height * 0.06,
                                  width:
                                      MediaQuery.of(context).size.width * 0.5,

                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(10),
                                    color: themeProvider.themeData.primaryColor,
                                  ),
                                  child: Padding(
                                    padding: EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        Icon(Icons.share, color: Colors.white,),
                                        SizedBox(width: 10),
                                        Text(
                                          "Share App Link",
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: ListTile(
                  leading: Icon(
                    Icons.developer_mode,
                    color: themeProvider.themeData.primaryIconTheme.color,
                  ),
                  title: Text(
                    "About Developer",
                    style: themeProvider.themeData.textTheme.bodyLarge,
                  ),
                  onTap: () => _showDeveloperSheet(context, themeProvider),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
