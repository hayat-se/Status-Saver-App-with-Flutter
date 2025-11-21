import 'dart:io';
import 'package:permission_handler/permission_handler.dart';

class PermissionService {
  /// Requests appropriate media/storage permissions across Android versions.
  static Future<bool> ensureMediaAccess() async {
    if (!Platform.isAndroid) return true;

    // Android 13+ → request granular permissions
    final sdk = await _sdkInt();
    if (sdk >= 33) {
      final images = await Permission.photos.request();
      final videos = await Permission.videos.request();
      return images.isGranted && videos.isGranted;
    }

    // Android 10-12
    final storage = await Permission.storage.request();
    return storage.isGranted;
  }

  static Future<int> _sdkInt() async {
    // Cheap way: Permission handler exposes no SDK API; use Platform.version when available.
    // If parsing fails, assume 33 to be safe.
    try {
      final v = Platform.version; // e.g., "Android 13 (SDK 33)"
      final sdkStr = RegExp(r"SDK\s(\d+)")
          .firstMatch(v)
          ?.group(1);
      return int.tryParse(sdkStr ?? "33") ?? 33;
    } catch (_) {
      return 33;
    }
  }
}
