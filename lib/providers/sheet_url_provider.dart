import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/storage_service.dart';

part 'sheet_url_provider.g.dart';

/// Manages the saved Google Apps Script Web App URL in local storage.
@Riverpod(keepAlive: true)
class SheetUrl extends _$SheetUrl {
  @override
  Future<String?> build() async {
    return ref.read(storageServiceProvider).getSheetUrl();
  }

  /// Saves [url] locally and updates provider state so the app routes to the scanner.
  Future<void> saveUrl(String url) async {
    final trimmed = url.trim();
    await ref.read(storageServiceProvider).saveSheetUrl(trimmed);
    state = AsyncData(trimmed);
  }

  /// Clears the saved URL from local storage.
  Future<void> clearUrl() async {
    await ref.read(storageServiceProvider).clearSheetUrl();
    state = const AsyncData(null);
  }
}
