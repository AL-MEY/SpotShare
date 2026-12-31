import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/widgets/app_top_bar.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/features/profile/presentation/widgets/profile_form.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Modifier le profil » : le formulaire de l'inscription, pré-rempli.
class ProfileEditPage extends ConsumerWidget {
  const ProfileEditPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.profile;
    // Le routeur n'ouvre l'app qu'une fois le profil chargé : il est là.
    final profile = ref.watch(currentProfileProvider).value;
    return Scaffold(
      appBar: AppTopBar(title: t.edit),
      body: SafeArea(
        child: profile == null
            ? const Center(child: CircularProgressIndicator())
            : ProfileForm(
                controller: profileEditControllerProvider,
                submitLabel: t.save,
                initial: profile,
                // Enregistré : retour au profil avec une confirmation.
                onSaved: () {
                  AppHaptics.success();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(t.saved)));
                  context.pop();
                },
              ),
      ),
    );
  }
}
