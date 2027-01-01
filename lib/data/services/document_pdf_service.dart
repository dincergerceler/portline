import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Pure-Dart, zero-external-PDF-dependency document scanner converter.
/// Takes a captured camera photo, applies orientation + crisp document clarity,
/// and wraps it inside a 100% standards-compliant PDF 1.4 file sized to A4.
class DocumentPdfService {
  /// Converts [sourceImage] to a crisp A4-fitted PDF file saved in temp dir.
  static Future<File?> imageToPdf(File sourceImage) async {
    if (!await sourceImage.exists()) return null;
    final rawBytes = await sourceImage.readAsBytes();
    final pdfBytes = await compute(_buildPdfFromImageBytes, rawBytes);
    if (pdfBytes == null || pdfBytes.isEmpty) return null;

    final tmp = await getTemporaryDirectory();
    final now = DateTime.now();
    final stamp =
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
    final outFile = File(p.join(tmp.path, 'Scan_$stamp.pdf'));
    await outFile.writeAsBytes(pdfBytes, flush: true);
    return outFile;
  }

  /// Pure function suitable for `compute()` or unit testing.
  static Uint8List? buildPdfBytesFromImage(Uint8List rawImageBytes) {
    return _buildPdfFromImageBytes(rawImageBytes);
  }
}

Uint8List? _buildPdfFromImageBytes(Uint8List rawBytes) {
  try {
    var decoded = img.decodeImage(rawBytes);
    if (decoded == null) return null;

    decoded = img.bakeOrientation(decoded);

    // Cap maximum dimension to 2200px so scanned PDFs remain crisp & fast
    const maxDim = 2200;
    if (decoded.width > maxDim || decoded.height > maxDim) {
      if (decoded.width >= decoded.height) {
        decoded = img.copyResize(decoded, width: maxDim);
      } else {
        decoded = img.copyResize(decoded, height: maxDim);
      }
    }

    // Subtle document clarity boost (crisp text & cleaner paper background)
    decoded = img.adjustColor(
      decoded,
      contrast: 1.12,
      brightness: 1.03,
    );

    final jpegBytes = Uint8List.fromList(img.encodeJpg(decoded, quality: 88));
    final imgW = decoded.width;
    final imgH = decoded.height;

    // Fit cleanly onto A4 page (595.28 x 841.89 pt), landscape if image is wider
    final isLandscape = imgW > imgH;
    final pageW = isLandscape ? 841.89 : 595.28;
    final pageH = isLandscape ? 595.28 : 841.89;
    const margin = 18.0;
    final maxW = pageW - margin * 2;
    final maxH = pageH - margin * 2;

    final scale = (maxW / imgW) < (maxH / imgH) ? (maxW / imgW) : (maxH / imgH);
    final drawW = imgW * scale;
    final drawH = imgH * scale;
    final drawX = (pageW - drawW) / 2.0;
    final drawY = (pageH - drawH) / 2.0;

    return _assembleSingleImagePdf(
      jpegBytes: jpegBytes,
      imgW: imgW,
      imgH: imgH,
      pageW: pageW,
      pageH: pageH,
      drawX: drawX,
      drawY: drawY,
      drawW: drawW,
      drawH: drawH,
    );
  } catch (_) {
    return null;
  }
}

Uint8List _assembleSingleImagePdf({
  required Uint8List jpegBytes,
  required int imgW,
  required int imgH,
  required double pageW,
  required double pageH,
  required double drawX,
  required double drawY,
  required double drawW,
  required double drawH,
}) {
  final out = BytesBuilder(copy: false);
  final offsets = <int>[0]; // index 0 = free object

  void writeAscii(String s) => out.add(ascii.encode(s));

  // Header + binary comment
  writeAscii('%PDF-1.4\n');
  out.add(const [0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);

  // 1: Catalog
  offsets.add(out.length);
  writeAscii('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

  // 2: Pages
  offsets.add(out.length);
  writeAscii('2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');

  // 3: Page
  offsets.add(out.length);
  writeAscii(
    '3 0 obj\n'
    '<< /Type /Page /Parent 2 0 R '
    '/MediaBox [0 0 ${pageW.toStringAsFixed(2)} ${pageH.toStringAsFixed(2)}] '
    '/Resources << /XObject << /Im0 4 0 R >> >> '
    '/Contents 5 0 R >>\n'
    'endobj\n',
  );

  // 4: Image XObject (DCTDecode = raw JPEG)
  offsets.add(out.length);
  writeAscii(
    '4 0 obj\n'
    '<< /Type /XObject /Subtype /Image '
    '/Width $imgW /Height $imgH '
    '/ColorSpace /DeviceRGB /BitsPerComponent 8 '
    '/Filter /DCTDecode /Length ${jpegBytes.length} >>\n'
    'stream\n',
  );
  out.add(jpegBytes);
  writeAscii('\nendstream\nendobj\n');

  // 5: Content stream placing image on page
  final contentStr =
      'q ${drawW.toStringAsFixed(2)} 0 0 ${drawH.toStringAsFixed(2)} '
      '${drawX.toStringAsFixed(2)} ${drawY.toStringAsFixed(2)} cm /Im0 Do Q\n';
  final contentBytes = ascii.encode(contentStr);
  offsets.add(out.length);
  writeAscii(
    '5 0 obj\n<< /Length ${contentBytes.length} >>\nstream\n',
  );
  out.add(contentBytes);
  writeAscii('endstream\nendobj\n');

  // XRef table
  final xrefOffset = out.length;
  writeAscii('xref\n0 ${offsets.length}\n');
  writeAscii('0000000000 65535 f \n');
  for (var i = 1; i < offsets.length; i++) {
    writeAscii('${offsets[i].toString().padLeft(10, '0')} 00000 n \n');
  }

  // Trailer
  writeAscii(
    'trailer\n<< /Size ${offsets.length} /Root 1 0 R >>\n'
    'startxref\n$xrefOffset\n%%EOF\n',
  );

  return out.toBytes();
}
