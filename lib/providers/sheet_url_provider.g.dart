// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sheet_url_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages the saved Google Apps Script Web App URL in local storage.

@ProviderFor(SheetUrl)
final sheetUrlProvider = SheetUrlProvider._();

/// Manages the saved Google Apps Script Web App URL in local storage.
final class SheetUrlProvider extends $AsyncNotifierProvider<SheetUrl, String?> {
  /// Manages the saved Google Apps Script Web App URL in local storage.
  SheetUrlProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sheetUrlProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sheetUrlHash();

  @$internal
  @override
  SheetUrl create() => SheetUrl();
}

String _$sheetUrlHash() => r'9e37fd88aff7492816de9f57e5e3f1faafc7d161';

/// Manages the saved Google Apps Script Web App URL in local storage.

abstract class _$SheetUrl extends $AsyncNotifier<String?> {
  FutureOr<String?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<String?>, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<String?>, String?>,
              AsyncValue<String?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
