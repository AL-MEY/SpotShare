import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/providers/submit_controller.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/profile/domain/entities/user_profile.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/avatar_picker.dart';
import 'package:spotshare/features/profile/presentation/widgets/bio_field.dart';
import 'package:spotshare/features/profile/presentation/widgets/display_name_field.dart';

// Photo, nom et bio : le même formulaire à l'inscription (vide) et dans
// « Modifier le profil » (pré-rempli avec [initial]).
// StatefulWidget pour les contrôleurs de texte seulement (état d'écran, pas métier).
class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({
    super.key,
    required this.controller,
    required this.submitLabel,
    this.initial,
    this.header,
    this.onSaved,
  });

  // Suit l'envoi : chargement, erreur, succès (la page appelante écoute le succès).
  final AsyncNotifierProvider<SubmitController, void> controller;
  final String submitLabel;
  final UserProfile? initial;
  final Widget? header;

  // Appelé une fois le profil enregistré (pas en cas d'erreur).
  final VoidCallback? onSaved;

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _displayName = TextEditingController(
    text: widget.initial?.displayName,
  );
  late final _bio = TextEditingController(text: widget.initial?.bio);

  @override
  void dispose() {
    _displayName.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final saveProfile = ref.read(saveProfileProvider);
    // copyWith garde la photo actuelle si aucune nouvelle n'est choisie.
    final profile =
        widget.initial?.copyWith(
          displayName: _displayName.text,
          bio: _bio.text,
        ) ??
        UserProfile(id: userId, displayName: _displayName.text, bio: _bio.text);
    final avatarPath = ref.read(pickedAvatarProvider);
    final controller = ref.read(widget.controller.notifier);
    await controller.submit(() => saveProfile(profile, avatarPath: avatarPath));
    if (mounted && !ref.read(widget.controller).hasError) {
      widget.onSaved?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    ref.listen(widget.controller, (_, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error, onRetry: _submit);
      }
    });
    final isLoading = ref.watch(widget.controller).isLoading;
    return SingleChildScrollView(
      padding: EdgeInsets.all(theme.spacing.spacingL),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: theme.spacing.spacingS,
          children: [
            ?widget.header,
            AvatarPicker(currentUrl: widget.initial?.avatarUrl),
            DisplayNameField(controller: _displayName),
            BioField(controller: _bio),
            AppButton(
              label: widget.submitLabel,
              isLoading: isLoading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
