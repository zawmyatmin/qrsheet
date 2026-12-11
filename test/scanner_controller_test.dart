import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qrsheet/models/scanner_state.dart';
import 'package:qrsheet/providers/auto_submit_provider.dart';
import 'package:qrsheet/providers/scanner_controller_provider.dart';
import 'package:qrsheet/providers/sheet_url_provider.dart';
import 'package:qrsheet/services/sheets_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeSheetsService extends SheetsService {
  final List<String> sentValues = [];
  bool shouldFail = false;

  @override
  Future<void> sendQrData({
    required String url,
    required String qrData,
    DateTime? timestamp,
  }) async {
    if (shouldFail) {
      throw const SheetsException('Network error');
    }
    sentValues.add(qrData);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeSheetsService fakeSheetsService;

  setUp(() {
    fakeSheetsService = _FakeSheetsService();
    SharedPreferences.setMockInitialValues({
      'google_sheet_web_app_url': 'https://script.google.com/macros/s/test/exec',
    });
  });

  Future<ProviderContainer> createContainer({bool autoSubmit = false}) async {
    SharedPreferences.setMockInitialValues({
      'google_sheet_web_app_url': 'https://script.google.com/macros/s/test/exec',
      'auto_submit_on_scan': autoSubmit,
    });
    final container = ProviderContainer(
      overrides: [
        sheetsServiceProvider.overrideWithValue(fakeSheetsService),
      ],
    );
    await container.read(sheetUrlProvider.future);
    await container.read(autoSubmitProvider.future);
    return container;
  }

  test('manual mode queues scanned QR without posting until submitted', () async {
    final container = await createContainer(autoSubmit: false);
    addTearDown(container.dispose);

    final notifier = container.read(scannerControllerProvider.notifier);

    await notifier.onQrDetected('QR-123');
    expect(fakeSheetsService.sentValues, isEmpty);
    expect(container.read(scannerControllerProvider).pendingValue, 'QR-123');

    // Subsequent scan while pending is ignored until submitted or cleared.
    await notifier.onQrDetected('QR-456');
    expect(container.read(scannerControllerProvider).pendingValue, 'QR-123');

    await notifier.submitPending();
    expect(fakeSheetsService.sentValues, ['QR-123']);
    final state = container.read(scannerControllerProvider);
    expect(state.pendingValue, isNull);
    expect(state.feedback, const ScanFeedback.success('QR-123'));
  });

  test('manual mode clearPending discards pending QR without posting', () async {
    final container = await createContainer(autoSubmit: false);
    addTearDown(container.dispose);

    final notifier = container.read(scannerControllerProvider.notifier);

    await notifier.onQrDetected('QR-123');
    expect(container.read(scannerControllerProvider).pendingValue, 'QR-123');

    notifier.clearPending();
    expect(container.read(scannerControllerProvider).pendingValue, isNull);
    expect(fakeSheetsService.sentValues, isEmpty);

    await notifier.onQrDetected('QR-456');
    expect(container.read(scannerControllerProvider).pendingValue, 'QR-456');
  });

  test('manual mode retains pendingValue when submit fails so user can retry', () async {
    final container = await createContainer(autoSubmit: false);
    addTearDown(container.dispose);

    fakeSheetsService.shouldFail = true;
    final notifier = container.read(scannerControllerProvider.notifier);

    await notifier.onQrDetected('QR-ERR');
    await notifier.submitPending();

    final failedState = container.read(scannerControllerProvider);
    expect(failedState.pendingValue, 'QR-ERR');
    expect(failedState.feedback, const ScanFeedback.error('Network error'));
    expect(fakeSheetsService.sentValues, isEmpty);

    fakeSheetsService.shouldFail = false;
    await notifier.submitPending();
    expect(fakeSheetsService.sentValues, ['QR-ERR']);
    expect(container.read(scannerControllerProvider).pendingValue, isNull);
  });

  test('auto-submit mode posts directly on scan without pendingValue', () async {
    final container = await createContainer(autoSubmit: true);
    addTearDown(container.dispose);

    final notifier = container.read(scannerControllerProvider.notifier);

    await notifier.onQrDetected('QR-AUTO');
    expect(fakeSheetsService.sentValues, ['QR-AUTO']);
    final state = container.read(scannerControllerProvider);
    expect(state.pendingValue, isNull);
    expect(state.feedback, const ScanFeedback.success('QR-AUTO'));
  });

  test('switching auto-submit on clears any pending QR code', () async {
    final container = await createContainer(autoSubmit: false);
    addTearDown(container.dispose);

    await container.read(scannerControllerProvider.notifier).onQrDetected('QR-1');
    expect(container.read(scannerControllerProvider).pendingValue, 'QR-1');

    await container.read(autoSubmitProvider.notifier).setAutoSubmit(true);
    expect(container.read(scannerControllerProvider).pendingValue, isNull);
  });
}
