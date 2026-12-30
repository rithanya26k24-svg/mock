import 'package:flutter_test/flutter_test.dart';
import 'package:seniorsync/config/api_config.dart';
import 'package:seniorsync/services/api_client.dart';

void main() {
  group('ApiClient.normalizeBaseUrl', () {
    test('preserves valid LAN, emulator, and localhost API URLs', () {
      expect(
        ApiClient.normalizeBaseUrl('http://10.145.48.179:3000/api'),
        'http://10.145.48.179:3000/api',
      );
      expect(
        ApiClient.normalizeBaseUrl(ApiConfig.emulatorBaseUrl),
        'http://10.0.2.2:3000/api',
      );
      expect(
        ApiClient.normalizeBaseUrl('127.0.0.1:3000'),
        'http://127.0.0.1:3000/api',
      );
    });

    test('strips accidentally pasted /api/health verification URL', () {
      expect(
        ApiClient.normalizeBaseUrl('http://10.145.48.179:3000/api/health'),
        'http://10.145.48.179:3000/api',
      );
      expect(
        ApiClient.normalizeBaseUrl('http://10.145.48.179:3000/api/health/'),
        'http://10.145.48.179:3000/api',
      );
      expect(
        ApiClient.normalizeBaseUrl('http://10.145.48.179:3000/health'),
        'http://10.145.48.179:3000/api',
      );
      expect(
        ApiClient.normalizeBaseUrl('http://10.145.48.179:3000/api/health/api'),
        'http://10.145.48.179:3000/api',
      );
    });

    test('empty input falls back to default base URL', () {
      expect(ApiClient.normalizeBaseUrl('  '), ApiConfig.defaultBaseUrl);
    });
  });
}
