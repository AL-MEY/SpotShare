import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/author_avatar.dart';
import 'package:spotshare/features/spot/domain/entities/spot_author.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/features/spot/presentation/widgets/author_profile_link.dart';
import 'package:spotshare/features/spot/presentation/widgets/relative_time.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Nom affichable, ou chaîne vide si l'auteur est inconnu ou sans nom.
String authorNameOf(SpotAuthor? author) => author?.displayName.trim() ?? '';

// Premier chargement en cours : ni nom ni « Auteur inconnu », pour éviter un clignotement.
bool isAuthorPending(AsyncValue<SpotAuthor?> author) =>
    !author.hasValue && !author.hasError;

class AuthorHeader extends ConsumerWidget {
  const AuthorHeader({
    super.key,
    required this.authorId,
    required this.date,
    required this.avatarSize,
    this.edited = false,
    this.children = const [],
  });

  final String authorId;
  final DateTime date;
  final double avatarSize;
  final bool edited;
  final List<Widget> children;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.appTheme;
    final t = context.t;
    final authorState = ref.watch(spotAuthorProvider(authorId));
    final author = authorState.value;
    final name = authorNameOf(author);
    final relative = formatRelativeTime(date, DateTime.now(), t);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: theme.spacing.spacingS,
      children: [
        AuthorProfileLink(
          authorId: authorId,
          child: AuthorAvatar(
            avatarUrl: author?.avatarUrl,
            size: avatarSize,
            name: name,
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthorProfileLink(
                authorId: authorId,
                child: Text(
                  name.isEmpty && !isAuthorPending(authorState)
                      ? t.spot.unknownAuthor
                      : name,
                  style: theme.textStyles.b2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                edited ? '$relative ${t.spot.reviews.edited}' : relative,
                style: theme.textStyles.b2.copyWith(
                  color: theme.colors.foregroundMuted,
                ),
              ),
              ...children,
            ],
          ),
        ),
      ],
    );
  }
}
