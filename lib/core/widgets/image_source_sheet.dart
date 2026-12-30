import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Demande d'où vient la photo ; null si la feuille est refermée sans choix.
Future<ImageSource?> showImageSourceSheet(BuildContext context) =>
    showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (_) => const ImageSourceSheet(),
    );

class ImageSourceSheet extends StatelessWidget {
  const ImageSourceSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t.common;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(t.takePhoto),
            onTap: AppHaptics.withSelection(
              () => Navigator.pop(context, ImageSource.camera),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(t.chooseFromGallery),
            onTap: AppHaptics.withSelection(
              () => Navigator.pop(context, ImageSource.gallery),
            ),
          ),
        ],
      ),
    );
  }
}
