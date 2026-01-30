import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';

class FilePickerHelper {
  static Future<PickedFile?> pickImage() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result == null) return null;
    final file = result.files.first;
    return PickedFile(name: file.name, bytes: file.bytes ?? Uint8List(0));
  }
}

class PickedFile {
  final String name;
  final Uint8List bytes;
  PickedFile({required this.name, required this.bytes});
}
