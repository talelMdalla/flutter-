import 'dart:io';
import 'dart:typed_data'; // Pour Uint8List
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:html' as html show File; // Pour web File
import 'package:image_picker_web/image_picker_web.dart'
    if (dart.library.html) 'package:image_picker_web/image_picker_web.dart';

Future<Uint8List?> pickImageBytes() async {
  final picker = ImagePicker();
  if (kIsWeb) {
    final webFile = await ImagePickerWeb
        .getImageAsBytes(); // Web : Retourne bytes directement
    return webFile; // Uint8List? ou null
  } else {
    final XFile? image =
        await picker.pickImage(source: ImageSource.gallery); // Mobile : Galerie
    if (image != null) {
      return await image.readAsBytes(); // Convert XFile to Uint8List
    }
    return null;
  }
}
