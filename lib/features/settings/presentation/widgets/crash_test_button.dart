import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class CrashTestButton extends StatelessWidget {
  const CrashTestButton({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t.settings;
    return AppButton(
      label: t.crashTest,
      variant: AppButtonVariant.outlined,
      onPressed: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(t.crashTestDone)));
        throw StateError('Crashlytics test error');
      },
    );
  }
}
