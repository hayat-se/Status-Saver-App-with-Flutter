class AppConstants {
  /// Default WhatsApp Status directory for modern Android (scoped path)
  static const String whatsappStatuses =
      "/storage/emulated/0/Android/media/com.whatsapp/WhatsApp/Media/.Statuses";

  /// WhatsApp Business (if you want to support it)
  static const String whatsappBusinessStatuses =
      "/storage/emulated/0/Android/media/com.whatsapp.w4b/WhatsApp Business/Media/.Statuses";

  /// App’s own saved folder
  static const String savedDir = "/storage/emulated/0/StatusSaver";

  static const supportedImageExts = [".jpg", ".jpeg", ".png", ".webp"];
  static const supportedVideoExts = [".mp4", ".3gp", ".mkv"];
}
