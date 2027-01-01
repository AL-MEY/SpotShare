import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

class UnreadableMedia extends StatelessWidget {
  const UnreadableMedia({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        Icons.broken_image_outlined,
        color: context.appTheme.colors.foregroundMuted,
        semanticLabel: context.t.spotEditor.photos.unreadable,
      ),
    );
  }
}
