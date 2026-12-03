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

// Connexion ou création de compte, selon ce que Firebase sait de l'e-mail (voir ContinueWithEmail).
class PasswordPage extends ConsumerStatefulWidget {
  const PasswordPage({required this.email, super.key});

  final String email;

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
    final continueWithEmail = ref.read(continueWithEmailProvider);
    ref
        .read(passwordControllerProvider.notifier)
        .submit(
          () =>
              continueWithEmail(email: widget.email, password: _password.text),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.auth.passwordStep;
    ref.listen(passwordControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final state = ref.watch(passwordControllerProvider);
    return Form(
      key: _formKey,
      child: StepPageLayout(
        onBack: context.pop,
        title: t.title,
        subtitle: t.subtitle,
        bottom: AppButton(
          label: t.submit,
          isLoading: state.isLoading,
          onPressed: _submit,
        ),
        children: [
          EmailSummaryTile(email: widget.email, onEdit: context.pop),
          PasswordField(controller: _password, onSubmitted: _submit),
          PasswordRequirements(controller: _password),
          // Proposé seulement après un mot de passe refusé : le compte existe, ce n'est pas une création.
          if (state case AsyncError(error: InvalidCredentialsFailure()))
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
