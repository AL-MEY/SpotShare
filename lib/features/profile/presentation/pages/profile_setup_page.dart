import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/onboarding_stepper.dart';
import 'package:spotshare/core/widgets/step_page_layout.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/avatar_picker.dart';
import 'package:spotshare/features/profile/presentation/widgets/display_name_field.dart';
import 'package:spotshare/features/profile/presentation/widgets/username_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Étape 1 de l'onboarding. Une fois le profil créé, le routeur passe de lui-même aux goûts.
class ProfileSetupPage extends ConsumerStatefulWidget {
  const ProfileSetupPage({super.key});

  @override
  ConsumerState<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends ConsumerState<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _displayName = TextEditingController();
  final _username = TextEditingController();

  @override
  void dispose() {
    _displayName.dispose();
    _username.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final createProfile = ref.read(createProfileProvider);
    final profile = UserProfile(
      id: userId,
      displayName: _displayName.text,
      bio: '',
      username: _username.text,
    );
    final avatarPath = ref.read(pickedAvatarProvider);
    ref
        .read(profileSetupControllerProvider.notifier)
        .submit(() => createProfile(profile, avatarPath: avatarPath));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    ref.listen(profileSetupControllerProvider, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error, onRetry: _submit);
      }
    });
    final isLoading = ref.watch(profileSetupControllerProvider).isLoading;
    return Form(
      key: _formKey,
      child: StepPageLayout(
        // Revenir en arrière avant d'avoir un profil, c'est quitter ce compte.
        onBack: isLoading ? null : () => ref.read(signOutProvider)(),
        headerTitle: t.onboarding.header,
        belowHeader: const OnboardingStepper(current: 0),
        title: t.profile.setupTitle,
        subtitle: t.profile.setupHint,
        bottom: AppButton(
          label: t.profile.setupSubmit,
          isLoading: isLoading,
          onPressed: _submit,
        ),
        children: [
          const AvatarPicker(),
          DisplayNameField(controller: _displayName),
          UsernameField(controller: _username),
        ],
      ),
    );
  }
}
