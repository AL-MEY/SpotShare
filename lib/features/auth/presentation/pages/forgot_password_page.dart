import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/step_page_layout.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({required this.initialEmail, super.key});

  final String initialEmail;

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _send() {
    if (!_formKey.currentState!.validate()) return;
    final sendResetEmail = ref.read(sendPasswordResetEmailProvider);
    ref
        .read(passwordResetControllerProvider.notifier)
        .submit(() => sendResetEmail(_email.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.forgotPassword;
    ref.listen(passwordResetControllerProvider, (previous, next) {
      switch (next) {
        case AsyncError(:final Failure error):
          showErrorBottomSheet(context, error);
        case AsyncData() when previous?.isLoading ?? false:
          AppHaptics.success();
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(t.sent)));
          context.pop();
        default:
      }
    });
    return Form(
      key: _formKey,
      child: StepPageLayout(
        onBack: context.pop,
        title: t.title,
        subtitle: t.hint,
        bottom: AppButton(
          label: t.submit,
          isLoading: ref.watch(passwordResetControllerProvider).isLoading,
          onPressed: _send,
        ),
        children: [EmailField(controller: _email, onSubmitted: _send)],
      ),
    );
  }
}
