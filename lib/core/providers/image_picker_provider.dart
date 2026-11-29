import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

// Surchargé dans les tests : aucun écran n'ouvre alors la vraie galerie.
final imagePickerProvider = Provider((ref) => ImagePicker());
