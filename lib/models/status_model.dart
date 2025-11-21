class StatusModel {
  final String path;
  final bool isVideo;
  final int? savedAt; // timestamp when status was saved


  StatusModel({
    required this.path,
    required this.isVideo,
    this.savedAt,
  });

  String get fileName => path.split("/").last;

  /// Check if expired
  int? get expireAt => savedAt != null ? savedAt! + 14 * 24 * 60 * 60 * 1000 : null;
}
