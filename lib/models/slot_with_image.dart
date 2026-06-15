import 'dart:io';
import '../models/template_model.dart';

class SlotWithImage {
  final PhotoSlot slot;
  final String? imagePath;
  
  SlotWithImage({
    required this.slot,
    this.imagePath,
  });
  
  bool get hasImage => imagePath != null && imagePath!.isNotEmpty;
  
  File? get imageFile {
    if (imagePath == null || imagePath!.isEmpty) return null;
    return File(imagePath!);
  }
}