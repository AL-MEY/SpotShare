import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/draft_media_tile.dart';
import 'package:spotshare/i18n/strings.g.dart';

// La case « + » à la suite des vignettes.
class AddMediaTile extends StatelessWidget {
  const AddMediaTile({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final radius = BorderRadius.circular(theme.radius.rM);
    return Semantics(
      button: true,
      label: context.t.spotEditor.photos.add,
      child: SizedBox.square(
        dimension: DraftMediaTile.size,
        child: Material(
          color: theme.colors.surfaceMuted,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: theme.colors.border,
              width: theme.stroke.strokeS,
            ),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Icon(
              Icons.add_a_photo_outlined,
              color: theme.colors.foregroundMuted,
            ),
          ),
        ),
      ),
    );
  }
}
