import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/author_avatar.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_header.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_profile_link.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Photo et nom de l'auteur du spot, en haut des infos de la carte : un tap ouvre son profil.
class FeedSpotAuthor extends ConsumerWidget {
  const FeedSpotAuthor({super.key, required this.authorId});

  final String authorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final authorState = ref.watch(spotAuthorProvider(authorId));
    final author = authorState.value;
    final name = authorNameOf(author);
    // Pendant le premier chargement : la photo seule, pas de « Auteur inconnu » qui clignote.
    final label = name.isEmpty && !isAuthorPending(authorState)
        ? context.t.spot.unknownAuthor
        : name;
    return AuthorProfileLink(
      authorId: authorId,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: theme.spacing.spacingXs,
        children: [
          AuthorAvatar(
            avatarUrl: author?.avatarUrl,
            size: theme.spacing.spacing2xl,
            name: name,
          ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textStyles.l1.copyWith(color: theme.colors.onMedia),
            ),
          ),
        ],
      ),
    );
  }
}
