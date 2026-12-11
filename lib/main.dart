import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/sheet_url_provider.dart';
import 'screens/scanner_screen.dart';
import 'screens/setup_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: QrSheetApp()));
}

class QrSheetApp extends ConsumerWidget {
  const QrSheetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheetUrlAsync = ref.watch(sheetUrlProvider);

    return MaterialApp(
      title: 'QR to Sheet',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: sheetUrlAsync.when(
        loading: () => const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Failed to load settings: $error'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(sheetUrlProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
        data: (url) {
          if (url == null || url.isEmpty) {
            return const SetupScreen();
          }
          return const ScannerScreen();
        },
      ),
    );
  }
}
