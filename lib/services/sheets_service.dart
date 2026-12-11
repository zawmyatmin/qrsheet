import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sheets_service.g.dart';

/// Exception thrown when sending QR data to Google Sheets fails.
class SheetsException implements Exception {
  final String message;

  const SheetsException(this.message);

  @override
  String toString() => message;
}

/// Sends scanned QR code payloads to a Google Apps Script Web App endpoint.
class SheetsService {
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  SheetsService({http.Client? client}) : _client = client ?? http.Client();

  /// Sends [qrData] and an ISO-8601 [timestamp] to [url] via HTTP POST.
  ///
  /// Handles HTTP 302 (and 301/303) redirects returned by Google Apps Script
  /// Web Apps by following the `Location` header with a GET request.
  Future<void> sendQrData({
    required String url,
    required String qrData,
    DateTime? timestamp,
  }) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
      throw const SheetsException('Invalid Google Sheet Web App URL.');
    }

    final payload = jsonEncode({
      'qr_data': qrData,
      'timestamp': (timestamp ?? DateTime.now()).toIso8601String(),
    });

    try {
      var response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: payload,
          )
          .timeout(_timeout);

      // Google Apps Script Web Apps respond to POST with a 302 redirect
      // to a script.googleusercontent.com URL that returns the JSON body on GET.
      if (response.statusCode == 301 ||
          response.statusCode == 302 ||
          response.statusCode == 303) {
        final location = response.headers['location'];
        if (location == null || location.isEmpty) {
          throw const SheetsException(
            'Server returned a redirect without a Location header.',
          );
        }
        response = await _client.get(Uri.parse(location)).timeout(_timeout);
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw SheetsException(
          'Request failed with status ${response.statusCode}.',
        );
      }

      // Check for application-level error returned by Apps Script JSON response.
      if (response.body.isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic> &&
              decoded['status'] == 'error') {
            throw SheetsException(
              decoded['message']?.toString() ?? 'Apps Script returned an error.',
            );
          }
        } on FormatException {
          // Non-JSON 2xx response is still treated as success.
        }
      }
    } on TimeoutException {
      throw const SheetsException(
        'Request timed out. Check your internet connection and try again.',
      );
    } on SheetsException {
      rethrow;
    } catch (e) {
      throw SheetsException('Failed to send data: $e');
    }
  }
}

@Riverpod(keepAlive: true)
SheetsService sheetsService(Ref ref) => SheetsService();
