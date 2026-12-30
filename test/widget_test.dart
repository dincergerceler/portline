import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:portline/data/services/local_server_service.dart';
import 'package:portline/domain/models/app_settings.dart';
import 'package:portline/domain/models/transfer_item.dart';

void main() {
  test('TransferItem formats sizes and extensions cleanly', () {
    final item = TransferItem(
      id: '1',
      name: 'tatil_foto.HEIC',
      path: '/tmp/tatil_foto.HEIC',
      sizeBytes: 3 * 1024 * 1024,
      mimeType: 'image/heic',
      direction: TransferDirection.outgoing,
      createdAt: DateTime(2026),
    );
    expect(item.extension, 'HEIC');
    expect(item.formattedSize, '3.0 MB');
  });

  test('LocalServerService serves web UI and enforces PIN when enabled', () async {
    final server = LocalServerService();
    const settings = AppSettings(
      deviceName: 'Test iPhone',
      port: 0,
      pinEnabled: true,
      pinCode: '123456',
    );

    final started = await server.start(settings);
    expect(started, isTrue);

    final client = HttpClient();
    try {
      // 1. Companion HTML loads
      final htmlReq = await client.get('127.0.0.1', server.activePort, '/');
      final htmlRes = await htmlReq.close();
      expect(htmlRes.statusCode, HttpStatus.ok);
      final htmlBody = await utf8.decoder.bind(htmlRes).join();
      expect(htmlBody, contains('Portline'));
      expect(htmlBody, contains('Test iPhone'));

      // 2. Protected endpoint rejects without PIN
      final unauthReq =
          await client.get('127.0.0.1', server.activePort, '/api/files');
      final unauthRes = await unauthReq.close();
      expect(unauthRes.statusCode, HttpStatus.unauthorized);
      await unauthRes.drain<void>();

      // 3. Protected endpoint succeeds with valid PIN
      final authReq =
          await client.get('127.0.0.1', server.activePort, '/api/files');
      authReq.headers.set('X-Portline-Pin', '123456');
      final authRes = await authReq.close();
      expect(authRes.statusCode, HttpStatus.ok);
      final filesJson = await utf8.decoder.bind(authRes).join();
      expect(jsonDecode(filesJson), isEmpty);
    } finally {
      client.close(force: true);
      await server.stop(notify: false);
    }
  });
}
