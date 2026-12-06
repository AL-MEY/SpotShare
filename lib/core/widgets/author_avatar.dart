import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class AuthorAvatar extends StatelessWidget {
  const AuthorAvatar({
    super.key,
    required this.avatarUrl,
    required this.size,
    this.name = '',
    this.highlighted = false,
  });

  final String? avatarUrl;
  final double size;
  final String name;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final url = avatarUrl;
    final initial = name.trim().isEmpty ? '' : name.trim()[0].toUpperCase();
    final foreground = highlighted ? colors.onAction : colors.foreground;
    final fallback = initial.isEmpty
        ? Icon(Icons.person, size: size * 0.6, color: colors.foregroundMuted)
        : Center(
            child: Text(
              initial,
              style: theme.textStyles.l1.copyWith(color: foreground),
            ),
          );
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return ExcludeSemantics(
      child: ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: ColoredBox(
            color: highlighted ? colors.action : colors.surfaceMuted,
            child: url == null
                ? fallback
                : CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.cover,
                    memCacheWidth: (size * dpr).round(),
                    placeholder: (_, _) => fallback,
                    errorWidget: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
