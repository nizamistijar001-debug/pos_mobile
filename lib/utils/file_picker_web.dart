// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

class FilePickerHelper {
  static Future<PickedFile?> pickImage() async {
    final input = html.FileUploadInputElement();
    input.accept = 'image/*';
    input.click();

    return await input.onChange.first.then((_) {
      final file = input.files?.first;
      if (file == null) return null;

      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);

      return reader.onLoad.first.then((_) {
        return PickedFile(
          name: file.name,
          bytes: reader.result as Uint8List,
        );
      });
    });
  }
}

class PickedFile {
  final String name;
  final Uint8List bytes;
  PickedFile({required this.name, required this.bytes});
}
