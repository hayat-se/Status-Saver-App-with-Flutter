import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/status_model.dart';
import '../../providers/status_provider.dart';
import '../../providers/theme_provider.dart';
import '../widgets/status_tile.dart';

class StatusesScreen extends StatefulWidget {
  const StatusesScreen({super.key});

  @override
  State<StatusesScreen> createState() => _StatusesScreenState();
}

class _StatusesScreenState extends State<StatusesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<StatusProvider>().loadStatuses());
    _tabController = TabController(length: 2, vsync: this);
  }

  Future<void> openWhatsApp() async {
    final Uri url = Uri.parse("whatsapp://chat");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not open WhatsApp');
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
      // makes sheet full height responsive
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
            mediaQuery.viewInsets.bottom + 16, // responsive for keyboard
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
                  label: Text("Send", style: themeProvider.themeData.textTheme.bodyMedium,),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<StatusProvider>();
    final themeProvider = context.watch<ThemeProvider>();

    // separate lists
    final images = p.statuses
        .where((s) => s.path.toLowerCase().endsWith(".jpg"))
        .toList();
    final videos = p.statuses
        .where((s) => s.path.toLowerCase().endsWith(".mp4"))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Status Saver",
          style: themeProvider.themeData.appBarTheme.titleTextStyle,
        ),
        backgroundColor: themeProvider.themeData.appBarTheme.backgroundColor,
        foregroundColor: themeProvider.themeData.appBarTheme.foregroundColor,
        toolbarHeight: 40,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Images"),
            Tab(text: "Videos"),
          ],
          labelColor: themeProvider.themeData.tabBarTheme.labelColor,
          unselectedLabelColor:
              themeProvider.themeData.tabBarTheme.unselectedLabelColor,
          indicatorColor: themeProvider.themeData.tabBarTheme.indicatorColor,
          indicatorSize: TabBarIndicatorSize.label,
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.send),
                color: themeProvider.themeData.iconTheme.color,
                tooltip: "Send WhatsApp Message",
                onPressed: () => _showSendMessageSheet(context, themeProvider),
              ),
              Positioned(
                  top: 3,
                  right: 10,
                  child: Icon(Icons.circle, color: Colors.red,size: 7,))
            ],
          ),

          IconButton(
            onPressed: () => openWhatsApp(),
            icon: const Icon(Icons.chat),
            color: themeProvider.themeData.iconTheme.color,
            tooltip: "Chat",
          ),
          const SizedBox(width: 15),
          IconButton(
            icon: const Icon(Icons.refresh),
            color: themeProvider.themeData.iconTheme.color,
            tooltip: "Send WhatsApp Message",
            onPressed: () => p.refreshAll(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: p.busy
                ? const Center(child: CircularProgressIndicator())
                : p.statuses.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 300,
                    child: Text(
                      "No statuses found.\n\nOpen WhatsApp and view some statuses first.",
                      textAlign: TextAlign.center,
                      style: themeProvider.themeData.textTheme.bodyLarge,
                    ),
                  ),
                  TextButton(
                    onPressed: openWhatsApp,
                    child: const Text("Open WhatsApp"),
                  ),
                ],
              ),
            )
                : TabBarView(
              controller: _tabController,
              children: [
                _buildGrid(images, p, themeProvider),
                _buildGrid(videos, p, themeProvider),
              ],
            ),
          )
        ],
      )
    );
  }

  Widget _buildGrid(
    List<StatusModel> list,
    StatusProvider p,
    ThemeProvider themeProvider,
  ) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "No items here.",
              style: themeProvider.themeData.textTheme.bodyMedium,
            ),
            TextButton(
              onPressed: openWhatsApp,
              child: const Text("Open WhatsApp"),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: list.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (_, i) {
        final item = list[i];
        return StatusTile(
          item: item,
          showSaveButton: true,
        );
      },
    );
  }
}
