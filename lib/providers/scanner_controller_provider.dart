import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/scanner_state.dart';
import '../services/sheets_service.dart';
import 'auto_submit_provider.dart';
import 'sheet_url_provider.dart';

part 'scanner_controller_provider.g.dart';

/// Coordinates QR scan deduplication, cooldowns, and Google Sheets submission.
@riverpod
class ScannerController extends _$ScannerController {
  static const Duration _duplicateCooldown = Duration(seconds: 3);

  @override
  ScannerState build() {
    ref.listen(autoSubmitProvider, (_, next) {
      if (next.value == true) {
        clearPending();
      }
    });
    return const ScannerState();
  }

  /// Processes a detected QR value, either queuing it for manual submit or posting directly.
  Future<void> onQrDetected(String rawValue) async {
    final trimmed = rawValue.trim();
    if (trimmed.isEmpty) return;

    // Prevent concurrent requests while a scan is currently being uploaded.
    if (state.isSending) return;

    final autoSubmit = ref.read(autoSubmitProvider).value ?? false;

    // In manual-submit mode, keep the current pending scan until submitted or cleared.
    if (!autoSubmit && state.pendingValue != null) return;

    // Prevent duplicate rapid scans of the exact same QR code within cooldown.
    final now = DateTime.now();
    if (state.lastScannedValue == trimmed && state.lastScannedAt != null) {
      if (now.difference(state.lastScannedAt!) < _duplicateCooldown) {
        return;
      }
    }

    if (!autoSubmit) {
      state = state.copyWith(
        pendingValue: trimmed,
        feedback: null,
      );
      return;
    }

    await _sendValue(trimmed, now);
  }

  /// Submits the currently pending scanned QR code to Google Sheets.
  Future<void> submitPending() async {
    final pending = state.pendingValue;
    if (pending == null || pending.isEmpty || state.isSending) return;
    await _sendValue(pending, DateTime.now(), clearPendingOnSuccess: true);
  }

  /// Clears the currently pending scanned QR code so the user can scan again.
  void clearPending() {
    if (state.pendingValue != null) {
      state = state.copyWith(pendingValue: null, feedback: null);
    }
  }

  Future<void> _sendValue(
    String value,
    DateTime now, {
    bool clearPendingOnSuccess = false,
  }) async {
    final url = ref.read(sheetUrlProvider).value;
    if (url == null || url.isEmpty) {
      state = state.copyWith(
        feedback: const ScanFeedback.error(
          'No Google Sheet URL configured. Please set one first.',
        ),
      );
      return;
    }

    state = state.copyWith(
      isSending: true,
      lastScannedValue: value,
      lastScannedAt: now,
      feedback: null,
    );

    try {
      await ref
          .read(sheetsServiceProvider)
          .sendQrData(url: url, qrData: value, timestamp: now);

      if (!ref.mounted) return;
      state = state.copyWith(
        isSending: false,
        pendingValue: clearPendingOnSuccess ? null : state.pendingValue,
        lastScannedAt: DateTime.now(),
        feedback: ScanFeedback.success(value),
      );
    } catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        isSending: false,
        lastScannedAt: DateTime.now(),
        feedback: ScanFeedback.error(e.toString()),
      );
    }
  }

  /// Clears transient feedback after it has been displayed to the user.
  void clearFeedback() {
    if (state.feedback != null) {
      state = state.copyWith(feedback: null);
    }
  }
}
