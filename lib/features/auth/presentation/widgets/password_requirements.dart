import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/domain/entities/password_policy.dart';
import 'package:spotshare/features/auth/presentation/widgets/password_requirement_row.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Jauge et règles d'un nouveau mot de passe, recalculées à chaque frappe.
class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({required this.controller, super.key});

  final TextEditingController controller;

  static const _barHeight = 4.0;
  static const _levels = 3;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final colors = theme.colors;
    final t = context.t.auth.requirements;
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) {
        final password = value.text;
        final score = PasswordPolicy.score(password);
        final strength = switch (score) {
          <= 1 => t.strength.weak,
          2 => t.strength.good,
          _ => t.strength.strong,
        };
        final strengthColor = score <= 1 ? colors.error : colors.success;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingS,
          children: [
            if (password.isNotEmpty)
              Row(
                spacing: theme.spacing.spacingS,
                children: [
                  Expanded(
                    child: Row(
                      spacing: theme.spacing.spacing2xs,
                      children: [
                        for (var i = 0; i < _levels; i++)
                          Expanded(
                            child: Container(
                              height: _barHeight,
                              decoration: BoxDecoration(
                                color: i < score
                                    ? strengthColor
                                    : colors.border,
                                borderRadius: BorderRadius.circular(
                                  theme.radius.full,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    strength,
                    style: theme.textStyles.b3.copyWith(
                      fontWeight: FontWeight.w600,
                      color: strengthColor,
                    ),
                  ),
                ],
              ),
            PasswordRequirementRow(
              label: t.minLength(min: PasswordPolicy.minLength),
              met: PasswordPolicy.hasMinLength(password),
            ),
            PasswordRequirementRow(
              label: t.digit,
              met: PasswordPolicy.hasDigit(password),
            ),
            PasswordRequirementRow(
              label: t.special,
              met: PasswordPolicy.hasSpecial(password),
            ),
          ],
        );
      },
    );
  }
}
