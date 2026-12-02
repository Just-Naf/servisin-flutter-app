import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageCompressorHelper {
  /// Foto kerusakan maks. 150 KB, foto KTP maks. 300 KB (Tabel 3.16 DPPL)
  static Future<String> compressToBase64(File file, {required int maxKB}) async {
    int quality = 75;
    Uint8List? bytes = await FlutterImageCompress.compressWithFile(
      file.absolute.path,
      minWidth: 800,
      minHeight: 800,
      quality: quality,
    );
    bytes ??= await file.readAsBytes();

    while (bytes!.lengthInBytes > maxKB * 1024 && quality > 20) {
      quality -= 15;
      bytes = await FlutterImageCompress.compressWithList(
        bytes,
        minWidth: 640,
        minHeight: 640,
        quality: quality,
      );
    }
    if (bytes.lengthInBytes > maxKB * 1024) {
      throw Exception('Ukuran foto masih melebihi $maxKB KB setelah dikompres.');
    }
    return base64Encode(bytes);
  }
}