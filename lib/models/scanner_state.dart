import 'package:freezed_annotation/freezed_annotation.dart';

part 'scanner_state.freezed.dart';

/// Represents the outcome of sending a scanned QR code to Google Sheets.
@freezed
sealed class ScanFeedback with _$ScanFeedback {
  const factory ScanFeedback.success(String scannedValue) = _Success;
  const factory ScanFeedback.error(String message) = _Error;
}

/// Immutable state for the QR scanner screen and submission lifecycle.
@freezed
sealed class ScannerState with _$ScannerState {
  const factory ScannerState({
    @Default(false) bool isSending,
    String? pendingValue,
    String? lastScannedValue,
    DateTime? lastScannedAt,
    ScanFeedback? feedback,
  }) = _ScannerState;
}
