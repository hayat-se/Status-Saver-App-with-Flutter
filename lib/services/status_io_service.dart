import 'dart:io';
import 'dart:convert';
import 'package:path/path.dart' as p;
import '../constants/app_constants.dart';
import '../models/status_model.dart';

class StatusIOService {
  static bool _isImage(String path) =>
      AppConstants.supportedImageExts.any((e) => path.toLowerCase().endsWith(e));
  static bool _isVideo(String path) =>
      AppConstants.supportedVideoExts.any((e) => path.toLowerCase().endsWith(e));

  /// Returns both images & videos found in the target statuses directory.
  // static Future<List<StatusModel>> listStatuses({bool business = false}) async {
  //   final base = business
  //       ? AppConstants.whatsappBusinessStatuses
  //       : AppConstants.whatsappStatuses;
  //   final dir = Directory(base);
  //   if (!await dir.exists()) return [];
  //
  //   final entries = await dir.list().toList();
  //   entries.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));
  //
  //   final items = <StatusModel>[];
  //   for (final e in entries) {
  //     final path = e.path;
  //     if (_isImage(path) || _isVideo(path)) {
  //       items.add(StatusModel(path: path, isVideo: _isVideo(path)));
  //     }
  //   }
  //   return items;
  // }

  static Future<List<StatusModel>> listStatuses({bool business = false}) async {
    final base = business
        ? AppConstants.whatsappBusinessStatuses
        : AppConstants.whatsappStatuses;
    final dir = Directory(base);
    if (!await dir.exists()) return [];

    final entries = await dir.list().toList();
    entries.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));

    final items = <StatusModel>[];

    for (final e in entries) {
      final path = e.path;
      if (_isImage(path) || _isVideo(path)) {
        final model = StatusModel(path: path, isVideo: _isVideo(path));

        // Auto-save status (if not already saved)
        await _autoSaveIfNeeded(model);

        items.add(model);
      }
    }

    return items;
  }
  static Future<void> _autoSaveIfNeeded(StatusModel status) async {
    final dstDir = await _ensureSavedDir();
    final dstPath = p.join(dstDir.path, p.basename(status.path));
    final dstFile = File(dstPath);

    if (!await dstFile.exists()) {
      final src = File(status.path);
      await src.copy(dstPath);

      final metaFile = File("$dstPath.meta");
      final data = {"timestamp": DateTime.now().millisecondsSinceEpoch};
      await metaFile.writeAsString(jsonEncode(data));
    }
  }


  /// Ensure saved directory exists.
  static Future<Directory> _ensureSavedDir() async {
    final dir = Directory(AppConstants.savedDir);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Copy a status file into the app's saved folder (keeps original filename)
  /// and store timestamp in a metadata file.
  static Future<File> saveStatus(StatusModel status) async {
    final src = File(status.path);
    final dstDir = await _ensureSavedDir();
    final dstPath = p.join(dstDir.path, p.basename(status.path));
    final savedFile = await src.copy(dstPath);

    // Save metadata with timestamp
    final metaFile = File("$dstPath.meta");
    final data = {"timestamp": DateTime.now().millisecondsSinceEpoch};
    await metaFile.writeAsString(jsonEncode(data));

    return savedFile;
  }

  /// Get list of saved statuses and auto-delete files older than 14-days.
  static Future<List<StatusModel>> listSaved() async {
    final dir = Directory(AppConstants.savedDir);
    if (!await dir.exists()) return [];

    final entries = await dir.list().toList();
    entries.sort((a, b) => b.statSync().modified.compareTo(a.statSync().modified));

    final items = <StatusModel>[];
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final e in entries) {
      final path = e.path;

      if (_isImage(path) || _isVideo(path)) {
        int? savedAt;
        final metaFile = File("$path.meta");

        if (await metaFile.exists()) {
          final meta = jsonDecode(await metaFile.readAsString());
          savedAt = meta["timestamp"] as int?;

          // Check expiry (older than 14-days = delete)
          if (savedAt != null && now - savedAt > (14 * 24 * 60 * 60 * 1000)) {
            try {
              await File(path).delete();
              await metaFile.delete();
            } catch (e) {
              // Ignore errors (e.g. already deleted)
            }
            continue; // skip expired files
          }
        }

        items.add(StatusModel(path: path, isVideo: _isVideo(path), savedAt: savedAt));
      }
    }

    return items;
  }



  /// Manually delete a saved status.
  static Future<void> deleteSaved(StatusModel status) async {
    final f = File(status.path);
    final metaFile = File("${status.path}.meta");

    if (await f.exists()) await f.delete();
    if (await metaFile.exists()) await metaFile.delete();
  }
}

