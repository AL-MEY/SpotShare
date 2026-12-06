import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/features/profile/domain/entities/profile_tab.dart';
import 'package:spotshare/features/profile/presentation/providers/profile_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

// « Spots » / « Favoris » sur mon profil.
class ProfileTabs extends ConsumerWidget {
  const ProfileTabs({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.profile.tabs;
    final tab = ref.watch(profileTabProvider);
    return Semantics(
      container: true,
      label: t.label,
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<ProfileTab>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: ProfileTab.spots,
              label: Text(t.spots),
              icon: const Icon(Icons.grid_view_rounded),
            ),
            ButtonSegment(
              value: ProfileTab.favorites,
              label: Text(t.favorites),
              icon: const Icon(Icons.favorite_rounded),
            ),
          ],
          selected: {tab},
          onSelectionChanged: (selection) {
            HapticFeedback.selectionClick();
            ref.read(profileTabProvider.notifier).select(selection.single);
          },
        ),
      ),
    );
  }
}
