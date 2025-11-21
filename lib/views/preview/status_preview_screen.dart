import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';
import '../../models/status_model.dart';
import '../../providers/status_provider.dart';

class StatusPreviewScreen extends StatefulWidget {
  final StatusModel item;
  const StatusPreviewScreen({super.key, required this.item});

  @override
  State<StatusPreviewScreen> createState() => _StatusPreviewScreenState();
}

class _StatusPreviewScreenState extends State<StatusPreviewScreen> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    if (widget.item.isVideo) {
      _controller = VideoPlayerController.file(File(widget.item.path))
        ..initialize().then((_) {
          setState(() {}); // refresh after init
          _controller?.play(); // autoplay
        });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StatusProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Media Preview
            Center(
              child: widget.item.isVideo
                  ? (_controller != null && _controller!.value.isInitialized
                  ? AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              )
                  : const CircularProgressIndicator(color: Colors.white))
                  : Image.file(File(widget.item.path)),
            ),

            // Close button (top left)
            Positioned(
              top: 15,
              left: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            // Floating action buttons (bottom center)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _actionButton(
                    icon: Icons.download,
                    label: "Save",
                    onTap: () async {
                      await provider.saveToGallery(widget.item);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Saved to Gallery")),
                        );
                      }
                    },
                  ),
                  _actionButton(
                    icon: Icons.share,
                    label: "Share",
                    onTap: () async {
                      await Share.shareXFiles(
                        [XFile(widget.item.path)],
                        text: "Check out this status!",
                      );
                    },
                  ),
                  _actionButton(
                    icon: Icons.delete,
                    label: "Delete",
                    color: Colors.red,
                    onTap: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Delete"),
                          content: const Text("Are you sure you want to delete this status?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text("Cancel"),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text("Delete"),
                            ),
                          ],
                        ),
                      );

                      if (confirm == true) {
                        await provider.deleteSaved(widget.item);
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Deleted successfully")),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),

            // Play / Pause button (center overlay for videos)
            if (widget.item.isVideo && _controller != null)
              Center(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _controller!.value.isPlaying
                          ? _controller!.pause()
                          : _controller!.play();
                    });
                  },
                  child: Icon(
                    _controller!.value.isPlaying ? Icons.pause_circle : Icons.play_circle,
                    size: 70,
                    color: Colors.white70,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color color = Colors.white,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: label,
          onPressed: onTap,
          backgroundColor: Colors.white24,
          foregroundColor: color,
          child: Icon(icon, size: 28),
        ),
        const SizedBox(height: 5),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
