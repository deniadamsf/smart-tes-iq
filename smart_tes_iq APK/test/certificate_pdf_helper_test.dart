import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_tes_iq/helpers/certificate_pdf_helper.dart';

void main() {
  test('buildSinglePagePdfFromRgba menghasilkan PDF 1.4 yang valid', () {
    const int width = 4;
    const int height = 4;
    final rgba = Uint8List(width * height * 4);
    for (int i = 0; i < rgba.length; i += 4) {
      rgba[i] = 13;
      rgba[i + 1] = 71;
      rgba[i + 2] = 161;
      rgba[i + 3] = 255;
    }

    final pdfBytes = CertificatePdfHelper.buildSinglePagePdfFromRgba(
      rgbaBytes: rgba,
      width: width,
      height: height,
    );

    final text = latin1.decode(pdfBytes);
    expect(text.startsWith('%PDF-1.4\n'), isTrue);
    expect(text.contains('/Type /Catalog'), isTrue);
    expect(text.contains('/Type /Page'), isTrue);
    expect(text.contains('/Subtype /Image'), isTrue);
    expect(text.contains('/Filter /FlateDecode'), isTrue);
    expect(text.contains('xref\n0 6\n'), isTrue);
    expect(text.contains('startxref\n'), isTrue);
    expect(text.trimRight().endsWith('%%EOF'), isTrue);
  });

  test('buildSinglePagePdfFromRgba melempar ArgumentError bila ukuran buffer salah', () {
    expect(
      () => CertificatePdfHelper.buildSinglePagePdfFromRgba(
        rgbaBytes: Uint8List(10),
        width: 4,
        height: 4,
      ),
      throwsArgumentError,
    );
  });
}
