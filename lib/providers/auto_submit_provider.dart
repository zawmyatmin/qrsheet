import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../services/storage_service.dart';

part 'auto_submit_provider.g.dart';

/// Manages whether scanned QR codes are posted automatically or require manual submit.
@Riverpod(keepAlive: true)
class AutoSubmit extends _$AutoSubmit {
  @override
  Future<bool> build() async {
    return ref.read(storageServiceProvider).getAutoSubmit();
  }

  /// Updates and persists the auto-submit preference.
  Future<void> setAutoSubmit(bool value) async {
    await ref.read(storageServiceProvider).saveAutoSubmit(value);
    state = AsyncData(value);
  }
}
