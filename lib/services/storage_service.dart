import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'storage_service.g.dart';

/// Persists and retrieves local app settings such as the Sheet URL and scan mode.
class StorageService {
  static const String _sheetUrlKey = 'google_sheet_web_app_url';
  static const String _autoSubmitKey = 'auto_submit_on_scan';

  Future<String?> getSheetUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(_sheetUrlKey)?.trim();
    if (url == null || url.isEmpty) return null;
    return url;
  }

  Future<void> saveSheetUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sheetUrlKey, url.trim());
  }

  Future<void> clearSheetUrl() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sheetUrlKey);
  }

  Future<bool> getAutoSubmit() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoSubmitKey) ?? false;
  }

  Future<void> saveAutoSubmit(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoSubmitKey, value);
  }
}

@Riverpod(keepAlive: true)
StorageService storageService(Ref ref) => StorageService();
