import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/auth/presentation/widgets/email_field.dart';
import 'package:spotshare/features/auth/presentation/widgets/password_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signUp() {
    if (!_formKey.currentState!.validate()) return;
    final signUp = ref.read(signUpProvider);
    ref
        .read(signUpControllerProvider.notifier)
        .submit(
          () => signUp(email: _email.text.trim(), password: _password.text),
        );
  }

  void _signInWithGoogle() {
    final signInWithGoogle = ref.read(signInWithGoogleProvider);
    ref.read(signUpControllerProvider.notifier).submit(signInWithGoogle.call);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.signUp;
    final spacing = context.appTheme.spacing;
    ref.listen(signUpControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error);
      }
    });
    final isLoading = ref.watch(signUpControllerProvider).isLoading;
    return Scaffold(
      appBar: AppBar(title: Text(t.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(spacing.spacingL),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing.spacingS,
              children: [
                EmailField(controller: _email),
                PasswordField(
                  controller: _password,
                  isNewPassword: true,
                  onSubmitted: _signUp,
                ),
                AppButton(
                  label: t.submit,
                  isLoading: isLoading,
                  onPressed: _signUp,
                ),
                AppButton(
                  label: context.t.auth.continueWithGoogle,
                  variant: AppButtonVariant.outlined,
                  onPressed: isLoading ? null : _signInWithGoogle,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
