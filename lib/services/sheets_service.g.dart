// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sheets_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(sheetsService)
final sheetsServiceProvider = SheetsServiceProvider._();

final class SheetsServiceProvider
    extends $FunctionalProvider<SheetsService, SheetsService, SheetsService>
    with $Provider<SheetsService> {
  SheetsServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sheetsServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sheetsServiceHash();

  @$internal
  @override
  $ProviderElement<SheetsService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SheetsService create(Ref ref) {
    return sheetsService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SheetsService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SheetsService>(value),
    );
  }
}

String _$sheetsServiceHash() => r'8ca41aa3e71b6f515a7f95e42bd95d2281867a07';
