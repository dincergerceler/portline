import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:portline/data/services/document_pdf_service.dart';
import 'package:portline/data/services/live_camera_service.dart';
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

  test('encodeBgraToJpeg handles padded iOS rowStride and produces valid JPEG', () {
    const width = 16;
    const height = 12;
    const paddedRowStride = 80; // > width * 4 (64), simulates iOS padding
    final bgra = Uint8List(paddedRowStride * height);
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final i = y * paddedRowStride + x * 4;
        bgra[i] = 200; // B
        bgra[i + 1] = 100; // G
        bgra[i + 2] = 50; // R
        bgra[i + 3] = 255; // A
      }
    }
    final jpeg = encodeBgraToJpeg(bgra, width, height, paddedRowStride);
    expect(jpeg, isNotNull);
    expect(jpeg!.length, greaterThan(50));
    expect(jpeg[0], 0xFF);
    expect(jpeg[1], 0xD8);
  });

  test('encodeNv12ToJpeg handles 2-plane iOS NV12 frames and produces valid JPEG', () {
    const width = 16;
    const height = 12;
    final yPlane = Uint8List(width * height)..fillRange(0, width * height, 140);
    final uvPlane = Uint8List(width * (height ~/ 2))
      ..fillRange(0, width * (height ~/ 2), 128);
    final jpeg = encodeNv12ToJpeg(yPlane, uvPlane, width, height, width, width);
    expect(jpeg, isNotNull);
    expect(jpeg!.length, greaterThan(50));
    expect(jpeg[0], 0xFF);
    expect(jpeg[1], 0xD8);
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

      // 4. Add two temp files and verify /api/files/zip returns a valid ZIP
      final tempDir = await Directory.systemTemp.createTemp('portline_test_');
      final f1 = File('${tempDir.path}/a.txt')..writeAsStringSync('hello');
      final f2 = File('${tempDir.path}/b.txt')..writeAsStringSync('world');
      await server.addOutgoingFiles([f1, f2]);

      final zipReq =
          await client.get('127.0.0.1', server.activePort, '/api/files/zip');
      zipReq.headers.set('X-Portline-Pin', '123456');
      final zipRes = await zipReq.close();
      expect(zipRes.statusCode, HttpStatus.ok);
      final zipBytes = await zipRes.fold<List<int>>([], (a, b) => a..addAll(b));
      expect(zipBytes.length, greaterThan(40));
      // ZIP magic header 'PK'
      expect(zipBytes[0], 0x50);
      expect(zipBytes[1], 0x4B);

      // 5. PWA manifest endpoint returns valid JSON
      final manReq =
          await client.get('127.0.0.1', server.activePort, '/manifest.json');
      final manRes = await manReq.close();
      expect(manRes.statusCode, HttpStatus.ok);
      final manJson =
          jsonDecode(await utf8.decoder.bind(manRes).join()) as Map<String, dynamic>;
      expect(manJson['short_name'], 'Portline');
      expect(manJson['display'], 'standalone');

      // 6. DELETE single file and DELETE all files
      final firstId = server.files.first.id;
      final delOneReq = await client.delete(
          '127.0.0.1', server.activePort, '/api/files/$firstId');
      delOneReq.headers.set('X-Portline-Pin', '123456');
      final delOneRes = await delOneReq.close();
      expect(delOneRes.statusCode, HttpStatus.ok);
      await delOneRes.drain<void>();
      expect(server.files.length, 1);

      final delAllReq =
          await client.delete('127.0.0.1', server.activePort, '/api/files');
      delAllReq.headers.set('X-Portline-Pin', '123456');
      final delAllRes = await delAllReq.close();
      expect(delAllRes.statusCode, HttpStatus.ok);
      await delAllRes.drain<void>();
      expect(server.files, isEmpty);

      await tempDir.delete(recursive: true);
    } finally {
      client.close(force: true);
      await server.stop(notify: false);
    }
  });

  test('DocumentPdfService builds valid PDF 1.4 from JPEG bytes', () {
    const width = 20;
    const height = 16;
    final bgra = Uint8List(width * height * 4)..fillRange(0, width * height * 4, 220);
    final jpeg = encodeBgraToJpeg(bgra, width, height, width * 4);
    expect(jpeg, isNotNull);

    final pdf = DocumentPdfService.buildPdfBytesFromImage(jpeg!);
    expect(pdf, isNotNull);
    final header = ascii.decode(pdf!.sublist(0, 8));
    final tail = ascii.decode(pdf.sublist(pdf.length - 6));
    expect(header, '%PDF-1.4');
    expect(tail.trim(), '%%EOF');
  });
}
