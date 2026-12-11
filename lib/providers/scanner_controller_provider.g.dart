// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'scanner_controller_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinates QR scan deduplication, cooldowns, and Google Sheets submission.

@ProviderFor(ScannerController)
final scannerControllerProvider = ScannerControllerProvider._();

/// Coordinates QR scan deduplication, cooldowns, and Google Sheets submission.
final class ScannerControllerProvider
    extends $NotifierProvider<ScannerController, ScannerState> {
  /// Coordinates QR scan deduplication, cooldowns, and Google Sheets submission.
  ScannerControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'scannerControllerProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$scannerControllerHash();

  @$internal
  @override
  ScannerController create() => ScannerController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScannerState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScannerState>(value),
    );
  }
}

String _$scannerControllerHash() => r'54f249b5768b7bafc9565a0391295c53e973c9bd';

/// Coordinates QR scan deduplication, cooldowns, and Google Sheets submission.

abstract class _$ScannerController extends $Notifier<ScannerState> {
  ScannerState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ScannerState, ScannerState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ScannerState, ScannerState>,
              ScannerState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
