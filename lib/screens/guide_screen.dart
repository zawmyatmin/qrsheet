import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Step-by-step guide screen explaining how to set up Google Sheets and Apps Script.
class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  static const String _appsScriptCode = '''function doPost(e) {
  try {
    var sheet = SpreadsheetApp.getActiveSpreadsheet().getActiveSheet();

    if (sheet.getLastRow() === 0) {
      sheet.appendRow(['Timestamp', 'QR Data']);
    }

    var body = JSON.parse(e.postData.contents);
    var timestamp = body.timestamp || new Date().toISOString();
    var qrData = body.qr_data || '';

    sheet.appendRow([timestamp, qrData]);

    return ContentService
      .createTextOutput(JSON.stringify({ status: 'success' }))
      .setMimeType(ContentService.MimeType.JSON);
  } catch (err) {
    return ContentService
      .createTextOutput(JSON.stringify({ status: 'error', message: err.toString() }))
      .setMimeType(ContentService.MimeType.JSON);
  }
}''';

  void _copyCode(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: _appsScriptCode));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Apps Script code copied to clipboard.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Sheet Setup Guide'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _StepCard(
              stepNumber: '1',
              title: 'Create or Open a Google Sheet',
              description:
                  'Open Google Sheets and create a new spreadsheet (or open an existing one) where you want scanned QR codes to be saved.',
            ),
            const SizedBox(height: 12),
            const _StepCard(
              stepNumber: '2',
              title: 'Open Apps Script',
              description:
                  'In the top menu, click Extensions > Apps Script. Delete any existing code in Code.gs.',
            ),
            const SizedBox(height: 12),
            _StepCard(
              stepNumber: '3',
              title: 'Paste the Script Code',
              description:
                  'Copy the code below, paste it into Code.gs, and click the Save icon (or Ctrl/Cmd + S).',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: SelectableText(
                      _appsScriptCode,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.tonalIcon(
                      onPressed: () => _copyCode(context),
                      icon: const Icon(Icons.copy, size: 18),
                      label: const Text('Copy Code'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const _StepCard(
              stepNumber: '4',
              title: 'Deploy as a Web App',
              description:
                  'Click Deploy > New deployment.\n'
                  '• Select type: Web app\n'
                  '• Execute as: Me\n'
                  '• Who has access: Anyone\n'
                  'Click Deploy and authorize access when prompted.',
            ),
            const SizedBox(height: 12),
            const _StepCard(
              stepNumber: '5',
              title: 'Copy & Save the Web App URL',
              description:
                  'Copy the generated Web app URL (starts with https://script.google.com/macros/s/.../exec) and paste it into the setup screen in this app.',
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Got it, Back to Setup'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String stepNumber;
  final String title;
  final String description;
  final Widget? child;

  const _StepCard({
    required this.stepNumber,
    required this.title,
    required this.description,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  child: Text(
                    stepNumber,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}
