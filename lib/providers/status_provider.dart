import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/status_model.dart';
import '../services/permission_services.dart';
import '../services/status_io_service.dart';

class StatusProvider extends ChangeNotifier {
  bool _busy = false;
  bool get busy => _busy;

  bool _useBusiness = false; // toggle to support WhatsApp Business folder
  bool get useBusiness => _useBusiness;

  set useBusiness(bool v) {
    if (_useBusiness != v) {
      _useBusiness = v;
      _saveUseBusiness(v); // save to prefs
      refreshAll();
    }
  }

  List<StatusModel> _statuses = [];
  List<StatusModel> get statuses => _statuses;

  List<StatusModel> _saved = [];
  List<StatusModel> get saved => _saved;

  StatusProvider() {
    _loadUseBusiness(); // load preference at init
  }

  Future<void> _saveUseBusiness(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("useBusiness", v);
  }

  Future<void> _loadUseBusiness() async {
    final prefs = await SharedPreferences.getInstance();
    _useBusiness = prefs.getBool("useBusiness") ?? false;
    notifyListeners();
    refreshAll();
  }

  Future<void> refreshAll() async {
    await Future.wait([loadStatuses(), loadSaved()]);
    notifyListeners();
  }

  Future<void> loadStatuses() async {
    _busy = true;
    notifyListeners();

    final ok = await PermissionService.ensureMediaAccess();
    if (!ok) {
      _statuses = [];
      _busy = false;
      notifyListeners();
      return;
    }

    _statuses = await StatusIOService.listStatuses(business: _useBusiness);

    // After auto-save, reload saved list
    await loadSaved();

    _busy = false;
    notifyListeners();
  }


  Future<void> loadSaved() async {
    _saved = await StatusIOService.listSaved();
    notifyListeners();
  }

  Future<void> save(StatusModel item) async {
    await StatusIOService.saveStatus(item);
    await loadSaved();
  }

  Future<void> deleteSaved(StatusModel item) async {
    await StatusIOService.deleteSaved(item);
    await loadSaved();
  }
  void removeFromSaved(StatusModel status) {
    _saved.removeWhere((s) => s.path == status.path);
    notifyListeners();
  }

  Future<void> saveToGallery(StatusModel item) async {
    final file = File(item.path);
    if (!await file.exists()) return;

    final result = await ImageGallerySaverPlus.saveFile(
      file.path,
      name: file.uri.pathSegments.last, // optional: keeps original file name
    );

    if (result['isSuccess'] == true) {
      // optional: reload saved list if you want to track gallery saves
      await loadSaved();
    }
  }
}
