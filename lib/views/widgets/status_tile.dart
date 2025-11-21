import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

import '../../models/status_model.dart';
import '../../services/status_io_service.dart';
import '../preview/status_preview_screen.dart';
import '../../providers/status_provider.dart';

class StatusTile extends StatefulWidget {
  final StatusModel item;
  final bool showSaveButton; // keep: default true for StatusScreen

  const StatusTile({super.key, required this.item, this.showSaveButton = true});

  @override
  State<StatusTile> createState() => _StatusTileState();
}

class _StatusTileState extends State<StatusTile> {
  Uint8List? _thumb;
  bool _downloaded = false;
  String _thumbForPath = ""; // guards async thumbnail races

  @override
  void initState() {
    super.initState();
    _syncDownloadedFlag();
    if (widget.item.isVideo) _generateThumb();
  }

  @override
  void didUpdateWidget(covariant StatusTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.path != widget.item.path) {
      // reset state for the new item
      _thumb = null;
      _thumbForPath = "";
      _syncDownloadedFlag();
      if (widget.item.isVideo) _generateThumb();
      setState(() {}); // ensure rebuild with cleared thumb
    }
  }

  void _syncDownloadedFlag() {
    final provider = context.read<StatusProvider>();
    _downloaded = provider.saved.any((s) => s.fileName == widget.item.fileName);
  }

  Future<void> _generateThumb() async {
    final requestedPath = widget.item.path;
    try {
      final data = await VideoThumbnail.thumbnailData(
        video: requestedPath,
        imageFormat: ImageFormat.PNG,
        maxWidth: 300,
        quality: 75,
      );
      if (!mounted) return;
      // If the tile has been reused for another item, ignore this result
      if (requestedPath != widget.item.path) return;

      setState(() {
        _thumbForPath = requestedPath;
        _thumb = data;
      });
    } catch (e) {
      debugPrint("Thumbnail generation failed: $e");
    }
  }

  Future<void> _saveStatus() async {
    try {
      final provider = context.read<StatusProvider>();
      await provider.save(widget.item);
      if (!mounted) return;
      setState(() => _downloaded = true);
    } catch (e) {
      debugPrint("❌ Save failed: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.item.isVideo;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          // Image or video thumbnail
          Positioned.fill(
            child: isVideo
                ? (_thumb != null && _thumbForPath == widget.item.path
                      ? Image.memory(_thumb!, fit: BoxFit.cover)
                      : Container(
                          color: Colors.black12,
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ))
                : Image.file(
                    File(widget.item.path),
                    fit: BoxFit.cover,
                    // key helps Image widget refresh when path changes
                    key: ValueKey(widget.item.path),
                  ),
          ),

          // Play icon overlay (videos only)
          if (isVideo)
            const Positioned.fill(
              child: IgnorePointer(
                child: Center(
                  child: Icon(
                    Icons.play_circle_fill,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),

          // Tap → preview
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StatusPreviewScreen(item: widget.item),
                    ),
                  );
                },
                onLongPress: () {
                  if (widget.item.savedAt != null) {
                    final expireAt = widget.item.savedAt! +(14 * 24 * 60 * 60 * 1000);
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => _RemainingTimeSheet(expireAt: expireAt),
                    );
                  }
                },
              ),
            ),
          ),

          // Save button (hide in SavedScreen by passing showSaveButton:false)
          if (widget.showSaveButton)
            Positioned(
              right: 8,
              bottom: 8,
              height: 30,
              width: 30,
              child: InkWell(
                onTap: _downloaded ? null : () async => _saveStatus(),
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green,
                  ),
                  child: Center(
                    child: Icon(Icons.download, color: Colors.white, size: 20),
                  ),
                ),
              ),
            ),
          if (widget.showSaveButton && _downloaded)
            const Positioned(
              right: 8,
              bottom: 8,
              height: 30,
              width: 30,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.green,
                ),
                child: Center(
                  child: Icon(Icons.done_all, color: Colors.white, size: 20),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RemainingTimeSheet extends StatefulWidget {
  final int expireAt;

  const _RemainingTimeSheet({required this.expireAt});

  @override
  State<_RemainingTimeSheet> createState() => _RemainingTimeSheetState();
}

class _RemainingTimeSheetState extends State<_RemainingTimeSheet> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemaining();
    });
  }

  void _updateRemaining() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final diff = widget.expireAt - now;

    if (diff <= 0) {
      _timer?.cancel();

      final provider = context.read<StatusProvider>();
      final expired = provider.saved.firstWhere(
            (s) => s.expireAt == widget.expireAt,
      );

      if (expired != null) {
        await StatusIOService.deleteSaved(expired);
        provider.removeFromSaved(expired);

        if (mounted) Navigator.pop(context);
      }

      if (mounted) {
        setState(() => _remaining = Duration.zero);
      }
    } else {
      if (mounted) {
        setState(() => _remaining = Duration(milliseconds: diff));
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final days = _remaining.inDays;
    final hours = _remaining.inHours % 24;
    final minutes = _remaining.inMinutes % 60;
    final seconds = _remaining.inSeconds % 60;

    final timeText = _remaining.inSeconds > 0
        ? "Time remaining to Delete: "
        "${days.toString().padLeft(2, '0')}d : "
        "${hours.toString().padLeft(2, '0')}h : "
        "${minutes.toString().padLeft(2, '0')}m : "
        "${seconds.toString().padLeft(2, '0')}s"
        : "Expired";

    return Container(
      padding: const EdgeInsets.all(16),
      height: 200,
      child: Center(
        child: Text(
          timeText,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
