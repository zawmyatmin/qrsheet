import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../models/scanner_state.dart';
import '../providers/auto_submit_provider.dart';
import '../providers/scanner_controller_provider.dart';
import '../providers/sheet_url_provider.dart';
import 'guide_screen.dart';
import 'setup_screen.dart';

/// Camera QR scanner screen that posts detected codes to the configured Google Sheet.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _cameraController = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void dispose() {
    _cameraController.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    final rawValue = capture.barcodes.firstOrNull?.rawValue;
    if (rawValue == null || rawValue.isEmpty) return;
    ref.read(scannerControllerProvider.notifier).onQrDetected(rawValue);
  }

  void _openGuide() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  void _openEditUrl() {
    final currentUrl = ref.read(sheetUrlProvider).value;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SetupScreen(
          initialUrl: currentUrl,
          isEditing: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scannerState = ref.watch(scannerControllerProvider);
    final autoSubmit = ref.watch(autoSubmitProvider).value ?? false;

    ref.listen<ScannerState>(scannerControllerProvider, (previous, next) {
      final feedback = next.feedback;
      if (feedback == null || feedback == previous?.feedback) return;

      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();

      feedback.when(
        success: (value) {
          messenger.showSnackBar(
            SnackBar(
              content: Text('Saved to Sheet: $value'),
              backgroundColor: Colors.green.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        error: (message) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Theme.of(context).colorScheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      );

      ref.read(scannerControllerProvider.notifier).clearFeedback();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('QR to Sheet'),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _cameraController,
            builder: (context, state, _) {
              final isTorchOn = state.torchState == TorchState.on;
              return IconButton(
                tooltip: 'Toggle Flash',
                onPressed: () => _cameraController.toggleTorch(),
                icon: Icon(
                  isTorchOn ? Icons.flash_on : Icons.flash_off,
                  color: isTorchOn ? Colors.amber : null,
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Switch Camera',
            onPressed: () => _cameraController.switchCamera(),
            icon: const Icon(Icons.cameraswitch_outlined),
          ),
          IconButton(
            tooltip: 'Setup Guide',
            onPressed: _openGuide,
            icon: const Icon(Icons.help_outline),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: _openEditUrl,
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _cameraController,
            onDetect: _onDetect,
          ),
          // Viewfinder overlay
          IgnorePointer(
            child: Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: scannerState.isSending
                        ? Colors.amber
                        : scannerState.pendingValue != null
                            ? Colors.tealAccent
                            : Colors.white.withValues(alpha: 0.85),
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          // Bottom status banner
          Positioned(
            left: 16,
            right: 16,
            bottom: 24,
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: scannerState.isSending
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Sending to Google Sheet...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      )
                    : scannerState.pendingValue != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.qr_code_2,
                                    color: Colors.tealAccent,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      scannerState.pendingValue!,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => ref
                                          .read(
                                            scannerControllerProvider.notifier,
                                          )
                                          .clearPending(),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        side: const BorderSide(
                                          color: Colors.white54,
                                        ),
                                      ),
                                      icon: const Icon(Icons.close, size: 18),
                                      label: const Text('Clear'),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () => ref
                                          .read(
                                            scannerControllerProvider.notifier,
                                          )
                                          .submitPending(),
                                      icon: const Icon(
                                        Icons.send_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Submit'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.qr_code_2,
                                color: Colors.white70,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Flexible(
                                child: Text(
                                  autoSubmit
                                      ? 'Point camera at a QR code to log it'
                                      : 'Point camera at a QR code to scan',
                                  style: const TextStyle(color: Colors.white),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
