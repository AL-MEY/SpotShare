import 'package:flutter/material.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';

// filled : action principale ; outlined : secondaire ; text : lien discret ; danger : lien rouge (supprimer) ;
// dangerFilled : pilule rouge (confirmer une suppression) ;
// muted : pilule grise ; onMedia : pilule translucide posée sur une photo.
enum AppButtonVariant {
  filled,
  outlined,
  text,
  danger,
  dangerFilled,
  muted,
  onMedia,
}

// large : 56 px, pleine action d'écran ; medium : 48 px, dans une carte ; small : 32 px, à côté d'un texte.
enum AppButtonSize { large, medium, small }

// Le style de base (forme, typo, hauteur large) vient des thèmes Material posés dans app_theme_impl.dart.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.size = AppButtonSize.large,
    this.icon,
    this.iconAtEnd = false,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  // L'icône après le libellé (« Suivant → ») plutôt qu'avant.
  final bool iconAtEnd;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final onPressed = isLoading || this.onPressed == null
        ? null
        : () {
            AppHaptics.tap();
            this.onPressed!();
          };
    final style = _sizeStyle(theme).merge(switch (variant) {
      AppButtonVariant.danger => TextButton.styleFrom(
        foregroundColor: colors.error,
      ),
      AppButtonVariant.dangerFilled => FilledButton.styleFrom(
        backgroundColor: colors.error,
        foregroundColor: Theme.of(context).colorScheme.onError,
      ),
      AppButtonVariant.muted => FilledButton.styleFrom(
        backgroundColor: colors.border,
        foregroundColor: colors.foreground,
      ),
      AppButtonVariant.onMedia => FilledButton.styleFrom(
        backgroundColor: colors.mediaButton,
        foregroundColor: colors.onMedia,
      ),
      _ => null,
    });
    final child = isLoading
        ? SizedBox.square(
            dimension: theme.spacing.spacingL,
            child: CircularProgressIndicator(strokeWidth: theme.stroke.strokeM),
          )
        : _content(theme);
    return switch (variant) {
      AppButtonVariant.filled ||
      AppButtonVariant.dangerFilled ||
      AppButtonVariant.muted ||
      AppButtonVariant.onMedia => FilledButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
      AppButtonVariant.text || AppButtonVariant.danger => TextButton(
        onPressed: onPressed,
        style: style,
        child: child,
      ),
    };
  }

  ButtonStyle _sizeStyle(AppTheme theme) {
    if (size == AppButtonSize.large) return const ButtonStyle();
    final small = size == AppButtonSize.small;
    final height = small ? theme.spacing.spacing2xl : theme.spacing.spacing4xl;
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: theme.spacing.spacingS),
      ),
      textStyle: WidgetStatePropertyAll(
        small
            ? theme.textStyles.b3.copyWith(
                fontWeight: theme.textStyles.l1.fontWeight,
              )
            : theme.textStyles.l1,
      ),
      // Le bouton reste petit à l'écran, mais sa zone tactile atteint 48 px.
      tapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  Widget _content(AppTheme theme) {
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    final icon = this.icon;
    if (icon == null) return text;
    final iconWidget = Icon(
      icon,
      size: size == AppButtonSize.large
          ? theme.spacing.spacingL
          : theme.spacing.spacingM,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: theme.spacing.spacingXs,
      children: [
        if (!iconAtEnd) iconWidget,
        Flexible(child: text),
        if (iconAtEnd) iconWidget,
      ],
    );
  }
}
