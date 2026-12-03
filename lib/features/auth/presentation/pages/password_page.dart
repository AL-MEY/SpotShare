import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/step_page_layout.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_summary_tile.dart';
import 'package:spotshare/features/auth/presentation/widgets/password_field.dart';
import 'package:spotshare/features/auth/presentation/widgets/password_requirements.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Connexion ou création de compte : l'écran e-mail a déjà demandé si le compte existe.
class PasswordPage extends ConsumerStatefulWidget {
  const PasswordPage({
    required this.email,
    this.isNewAccount = false,
    super.key,
  });

  final String email;
  final bool isNewAccount;

  @override
  ConsumerState<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends ConsumerState<PasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final email = widget.email;
    final password = _password.text;
    final signUp = ref.read(signUpWithEmailProvider);
    final signIn = ref.read(signInWithEmailProvider);
    ref
        .read(passwordControllerProvider.notifier)
        .submit(
          () => widget.isNewAccount
              ? signUp(email: email, password: password)
              : signIn(email: email, password: password),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.auth.passwordStep;
    final isNew = widget.isNewAccount;
    ref.listen(passwordControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    return Form(
      key: _formKey,
      child: StepPageLayout(
        onBack: context.pop,
        title: isNew ? t.signUpTitle : t.signInTitle,
        subtitle: isNew ? t.signUpSubtitle : t.signInSubtitle,
        bottom: AppButton(
          label: isNew ? t.signUp : t.signIn,
          isLoading: ref.watch(passwordControllerProvider).isLoading,
          onPressed: _submit,
        ),
        children: [
          EmailSummaryTile(email: widget.email, onEdit: context.pop),
          PasswordField(
            controller: _password,
            onSubmitted: _submit,
            isNew: isNew,
          ),
          if (isNew)
            PasswordRequirements(controller: _password)
          else
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                variant: AppButtonVariant.text,
                label: t.forgot,
                onPressed: () =>
                    context.push(AppRoutes.forgotPassword, extra: widget.email),
              ),
            ),
        ],
      ),
    );
  }
}
