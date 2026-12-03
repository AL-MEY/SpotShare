import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/i18n/strings.g.dart';

// ponytail: liens inertes tant que les pages CGU / confidentialité n'existent pas.
class LegalNotice extends StatelessWidget {
  const LegalNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.auth.emailStep;
    final link = TextStyle(
      color: theme.colors.foreground,
      decoration: TextDecoration.underline,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: t.legalPrefix),
          TextSpan(text: t.terms, style: link),
          TextSpan(text: t.legalMiddle),
          TextSpan(text: t.privacy, style: link),
          TextSpan(text: t.legalSuffix),
        ],
      ),
      style: theme.textStyles.b3.copyWith(color: theme.colors.foregroundMuted),
      textAlign: TextAlign.center,
    );
  }
}
