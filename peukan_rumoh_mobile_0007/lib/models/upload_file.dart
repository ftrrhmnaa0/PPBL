import 'dart:typed_data';

class UploadFile {
  final String name;
  final Uint8List bytes;

  UploadFile({
    required this.name,
    required this.bytes,
  });

  String get sizeText {
    return '${(bytes.length / 1024).toStringAsFixed(0)} KB';
  }
}