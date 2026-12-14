import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Generator PDF 1.4 satu halaman (A4 portrait) tanpa dependensi eksternal.
///
/// Mengonversi buffer piksel RGBA menjadi image XObject terkompresi FlateDecode
/// agar sertifikat resolusi tinggi dapat dibagikan langsung dalam format PDF.
class CertificatePdfHelper {
  static const double _a4Width = 595.28;
  static const double _a4Height = 841.89;
  static const double _pageMargin = 24.0;

  /// Membangun file PDF valid satu halaman berisi gambar dari [rgbaBytes].
  static Uint8List buildSinglePagePdfFromRgba({
    required Uint8List rgbaBytes,
    required int width,
    required int height,
  }) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('Dimensi gambar harus lebih besar dari nol.');
    }
    final expectedLength = width * height * 4;
    if (rgbaBytes.length != expectedLength) {
      throw ArgumentError(
        'Panjang buffer RGBA (${rgbaBytes.length}) tidak cocok dengan $width x $height x 4 ($expectedLength).',
      );
    }

    // Konversi RGBA ke RGB dengan alpha-blending di atas latar putih (255,255,255).
    final rgb = Uint8List(width * height * 3);
    int src = 0;
    int dst = 0;
    while (src < rgbaBytes.length) {
      final int r = rgbaBytes[src];
      final int g = rgbaBytes[src + 1];
      final int b = rgbaBytes[src + 2];
      final int a = rgbaBytes[src + 3];
      if (a == 255) {
        rgb[dst] = r;
        rgb[dst + 1] = g;
        rgb[dst + 2] = b;
      } else if (a == 0) {
        rgb[dst] = 255;
        rgb[dst + 1] = 255;
        rgb[dst + 2] = 255;
      } else {
        final int invA = 255 - a;
        rgb[dst] = ((r * a) + (255 * invA)) ~/ 255;
        rgb[dst + 1] = ((g * a) + (255 * invA)) ~/ 255;
        rgb[dst + 2] = ((b * a) + (255 * invA)) ~/ 255;
      }
      src += 4;
      dst += 3;
    }

    final Uint8List compressedRgb = Uint8List.fromList(zlib.encode(rgb));

    // Hitung ukuran gambar di halaman A4 dengan tetap menjaga rasio aspek.
    final double maxDrawW = _a4Width - (_pageMargin * 2);
    final double maxDrawH = _a4Height - (_pageMargin * 2);
    final double scaleW = maxDrawW / width;
    final double scaleH = maxDrawH / height;
    final double scale = scaleW < scaleH ? scaleW : scaleH;
    final double drawW = width * scale;
    final double drawH = height * scale;
    final double offsetX = (_a4Width - drawW) / 2.0;
    final double offsetY = (_a4Height - drawH) / 2.0;

    final String contentStream =
        'q\n${drawW.toStringAsFixed(2)} 0 0 ${drawH.toStringAsFixed(2)} '
        '${offsetX.toStringAsFixed(2)} ${offsetY.toStringAsFixed(2)} cm\n/Im0 Do\nQ\n';
    final List<int> contentBytes = ascii.encode(contentStream);

    final BytesBuilder pdf = BytesBuilder(copy: false);
    final List<int> offsets = <int>[0]; // index 0 tidak dipakai (obj 0 = free)

    void writeAscii(String s) {
      pdf.add(ascii.encode(s));
    }

    writeAscii('%PDF-1.4\n');
    pdf.add(<int>[0x25, 0xE2, 0xE3, 0xCF, 0xD3, 0x0A]);

    // 1 0 obj: Catalog
    offsets.add(pdf.length);
    writeAscii('1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n');

    // 2 0 obj: Pages
    offsets.add(pdf.length);
    writeAscii('2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n');

    // 3 0 obj: Page
    offsets.add(pdf.length);
    writeAscii(
      '3 0 obj\n<< /Type /Page /Parent 2 0 R '
      '/MediaBox [0 0 ${_a4Width.toStringAsFixed(2)} ${_a4Height.toStringAsFixed(2)}] '
      '/Resources << /XObject << /Im0 5 0 R >> >> '
      '/Contents 4 0 R >>\nendobj\n',
    );

    // 4 0 obj: Contents
    offsets.add(pdf.length);
    writeAscii('4 0 obj\n<< /Length ${contentBytes.length} >>\nstream\n');
    pdf.add(contentBytes);
    writeAscii('\nendstream\nendobj\n');

    // 5 0 obj: Image XObject
    offsets.add(pdf.length);
    writeAscii(
      '5 0 obj\n<< /Type /XObject /Subtype /Image '
      '/Width $width /Height $height '
      '/ColorSpace /DeviceRGB /BitsPerComponent 8 '
      '/Filter /FlateDecode /Length ${compressedRgb.length} >>\nstream\n',
    );
    pdf.add(compressedRgb);
    writeAscii('\nendstream\nendobj\n');

    // Cross-reference table
    final int xrefOffset = pdf.length;
    writeAscii('xref\n0 ${offsets.length}\n');
    writeAscii('0000000000 65535 f \n');
    for (int i = 1; i < offsets.length; i++) {
      final String off = offsets[i].toString().padLeft(10, '0');
      writeAscii('$off 00000 n \n');
    }

    writeAscii(
      'trailer\n<< /Size ${offsets.length} /Root 1 0 R >>\n'
      'startxref\n$xrefOffset\n%%EOF\n',
    );

    return pdf.toBytes();
  }
}
