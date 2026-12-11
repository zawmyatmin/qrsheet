import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/auto_submit_provider.dart';
import '../providers/sheet_url_provider.dart';
import 'guide_screen.dart';

/// Screen for configuring or updating the Google Apps Script Web App URL.
class SetupScreen extends ConsumerStatefulWidget {
  final String? initialUrl;
  final bool isEditing;

  const SetupScreen({super.key, this.initialUrl, this.isEditing = false});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.initialUrl ?? '');
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  String? _validateUrl(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter your Google Apps Script Web App URL.';
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      return 'Please enter a valid URL (e.g. https://script.google.com/...).';
    }
    if (uri.scheme != 'https' && uri.scheme != 'http') {
      return 'URL must start with https:// or http://.';
    }
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(sheetUrlProvider.notifier).saveUrl(_urlController.text);
      if (!mounted) return;

      if (widget.isEditing) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google Sheet URL updated.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _openGuide() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const GuideScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final autoSubmit = ref.watch(autoSubmitProvider).value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Settings' : 'Setup Google Sheet'),
        actions: [
          IconButton(
            tooltip: 'Setup Guide',
            onPressed: _openGuide,
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 64,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.isEditing
                          ? 'Update Webhook URL'
                          : 'Connect Your Google Sheet',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Paste the deployed Google Apps Script Web App URL. '
                      'Scanned QR codes will be appended as new rows automatically.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _urlController,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      maxLines: 3,
                      minLines: 1,
                      decoration: const InputDecoration(
                        labelText: 'Apps Script Web App URL',
                        hintText: 'https://script.google.com/macros/s/.../exec',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.link),
                      ),
                      validator: _validateUrl,
                      onFieldSubmitted: (_) => _save(),
                      onTapOutside: (event) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                    ),
                    const SizedBox(height: 16),
                    Card.outlined(
                      margin: EdgeInsets.zero,
                      child: SwitchListTile(
                        title: const Text('Auto-post on scan'),
                        subtitle: Text(
                          autoSubmit
                              ? 'Post scanned QR codes directly to the sheet.'
                              : 'Show a Submit button after scanning before posting.',
                        ),
                        value: autoSubmit,
                        onChanged: (value) {
                          ref
                              .read(autoSubmitProvider.notifier)
                              .setAutoSubmit(value);
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(_isSaving ? 'Saving...' : 'Save & Continue'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _openGuide,
                      icon: const Icon(Icons.menu_book_outlined),
                      label: const Text('View Google Sheet Setup Guide'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
