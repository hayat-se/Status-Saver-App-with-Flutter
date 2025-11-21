import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../providers/status_provider.dart';
import '../../providers/theme_provider.dart'; // ✅ Import ThemeProvider
import '../widgets/status_tile.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<StatusProvider>().loadSaved());
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> openWhatsApp() async {
    final Uri whatsappUrl = Uri.parse("whatsapp://chat");
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl);
    } else {
      throw "Could not open WhatsApp";
    }
  }

  void _showSendMessageSheet(
      BuildContext context,
      ThemeProvider themeProvider,
      ) {
    final numberController = TextEditingController(text: "+92",);
    final messageController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // ✅ makes sheet full height responsive
      backgroundColor: themeProvider.themeData.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final mediaQuery = MediaQuery.of(ctx);
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom:
            mediaQuery.viewInsets.bottom + 16, // ✅ responsive for keyboard
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  "Send WhatsApp Message",
                  style: themeProvider.themeData.textTheme.titleLarge!.copyWith(
                    color: themeProvider.themeData.textTheme.titleMedium!.color,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: numberController,
                  keyboardType: TextInputType.phone,
                  style: themeProvider.themeData.textTheme.titleMedium,
                  decoration: InputDecoration(
                    labelText: "Number (with country code)",
                    labelStyle: TextStyle(color: themeProvider.themeData.textTheme.titleMedium!.color),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: messageController,
                  maxLines: 5,
                  style: themeProvider.themeData.textTheme.titleMedium,
                  decoration: InputDecoration(
                    labelText: "Message",
                    labelStyle: TextStyle(color: themeProvider.themeData.textTheme.titleMedium!.color),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () async {
                    final number = numberController.text.trim();
                    final message = messageController.text.trim();
                    if (number.isEmpty || message.isEmpty) return;

                    final url = Uri.parse(
                      "https://wa.me/$number?text=${Uri.encodeComponent(message)}",
                    );

                    if (await canLaunchUrl(url)) {
                      await launchUrl(
                        url,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Could not open WhatsApp"),
                        ),
                      );
                    }
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:Colors.white,
                    foregroundColor:
                    themeProvider.themeData.colorScheme.onSecondary,
                  ),
                  icon: const Icon(Icons.send),
                  label: Text("Send", style: themeProvider.themeData.primaryTextTheme.bodyLarge,),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void showGuideBottomSheet(BuildContext context, ThemeProvider themeProvider, String assetPath) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: themeProvider.themeData.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        final mediaQuery = MediaQuery.of(ctx);
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: mediaQuery.viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Guide Image
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),

              // Got It button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: themeProvider.themeData.primaryColor,
                    foregroundColor: themeProvider.themeData.colorScheme.onSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    "Got It",
                    style:themeProvider.themeData.textTheme.titleMedium,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    final p = context.watch<StatusProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Saved Statuses",
          style: themeProvider.themeData.appBarTheme.titleTextStyle,
        ),
        backgroundColor: themeProvider.themeData.appBarTheme.backgroundColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            color: themeProvider.themeData.iconTheme.color,
            tooltip: "Refresh statuses",
            onPressed: () => p.refreshAll(),
          ),
          IconButton(
            icon: const Icon(Icons.send),
            color: themeProvider.themeData.iconTheme.color,
            tooltip: "Send WhatsApp Message",
            onPressed: () => _showSendMessageSheet(context, themeProvider),
          ),
          SizedBox(width: 10,)
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Images"),
            Tab(text: "Videos"),
          ],
          labelColor: themeProvider.themeData.tabBarTheme.labelColor,
          unselectedLabelColor: themeProvider.themeData.tabBarTheme.unselectedLabelColor,
          indicatorColor: themeProvider.themeData.tabBarTheme.indicatorColor,
          indicatorSize: TabBarIndicatorSize.label,
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Images Tab (isVideo == false)
          p.saved.where((item) => !item.isVideo).isEmpty
              ? _buildEmptyState(themeProvider)
              : GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: p.saved.where((item) => !item.isVideo).length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (_, i) {
              final images = p.saved.where((item) => !item.isVideo).toList();
              return StatusTile(item: images[i], showSaveButton: false,);
            },
          ),

          // Videos Tab (isVideo == true)
          p.saved.where((item) => item.isVideo).isEmpty
              ? _buildEmptyState(themeProvider)
              : GridView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: p.saved.where((item) => item.isVideo).length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (_, i) {
              final videos = p.saved.where((item) => item.isVideo).toList();
              return StatusTile(item: videos[i], showSaveButton: false,);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeProvider themeProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "No saved statuses yet.",
            style:themeProvider.themeData.textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: (){
              return showGuideBottomSheet(context, themeProvider, "assets/images/guide.png" );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: themeProvider.themeData.primaryColor,
              foregroundColor: themeProvider.themeData.colorScheme.onSecondary,
            ),
            icon: Icon(Icons.chat, color: themeProvider.themeData.iconTheme.color,),
            label: Text("How to Use ?", style: themeProvider.themeData.textTheme.titleMedium,),
          ),
        ],
      ),
    );
  }
}
