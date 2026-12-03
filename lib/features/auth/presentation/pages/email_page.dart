import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/step_page_layout.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_field.dart';
import 'package:spotshare/features/auth/presentation/widgets/legal_notice.dart';
import 'package:spotshare/features/auth/presentation/widgets/or_divider.dart';
import 'package:spotshare/i18n/strings.g.dart';

class EmailPage extends ConsumerStatefulWidget {
  const EmailPage({super.key});

  @override
  ConsumerState<EmailPage> createState() => _EmailPageState();
}

class _EmailPageState extends ConsumerState<EmailPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim();
    final isEmailRegistered = ref.read(isEmailRegisteredProvider);
    var registered = false;
    await ref
        .read(emailControllerProvider.notifier)
        .submit(() async => registered = await isEmailRegistered(email));
    if (!mounted || ref.read(emailControllerProvider).hasError) return;
    await context.push(
      registered ? AppRoutes.authPassword : AppRoutes.authSignUp,
      extra: email,
    );
  }

  void _signInWithGoogle() {
    final signInWithGoogle = ref.read(signInWithGoogleProvider);
    ref.read(emailControllerProvider.notifier).submit(signInWithGoogle.call);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.auth;
    ref.listen(emailControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final isLoading = ref.watch(emailControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: StepPageLayout(
        onBack: context.pop,
        title: t.emailStep.title,
        subtitle: t.emailStep.subtitle,
        bottom: const LegalNotice(),
        children: [
          EmailField(controller: _email, onSubmitted: _continue),
          AppButton(
            label: t.emailStep.submit,
            isLoading: isLoading,
            onPressed: _continue,
          ),
          const OrDivider(),
          AppButton(
            label: t.continueWithGoogle,
            variant: AppButtonVariant.outlined,
            isLoading: isLoading,
            onPressed: _signInWithGoogle,
          ),
        ],
      ),
    );
  }
}
