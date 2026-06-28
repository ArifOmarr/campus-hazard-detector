import 'package:image/image.dart' as img;
import 'dart:io';

Future<File> resizeImage(File file) async {
  final bytes = await file.readAsBytes();
  final image = img.decodeImage(bytes)!;

  final resized = img.copyResize(image, width: 640);

  final newFile = File(file.path)
    ..writeAsBytesSync(img.encodeJpg(resized, quality: 70));

  return newFile;
}
