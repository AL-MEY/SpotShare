import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';

class PasswordRequirementRow extends StatelessWidget {
  const PasswordRequirementRow({
    required this.label,
    required this.met,
    super.key,
  });

  final String label;
  final bool met;

  static const _dotSize = 20.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    return Semantics(
      checked: met,
      child: Row(
        spacing: theme.spacing.spacingS,
        children: [
          Container(
            width: _dotSize,
            height: _dotSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: met ? colors.success : null,
              border: met
                  ? null
                  : Border.all(
                      color: colors.border,
                      width: theme.stroke.strokeM,
                    ),
            ),
            child: met
                ? Icon(
                    Icons.check,
                    size: theme.spacing.spacingS,
                    color: colors.background,
                  )
                : null,
          ),
          Expanded(
            child: Text(
              label,
              style: theme.textStyles.b2.copyWith(
                color: met ? colors.foreground : colors.foregroundMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
