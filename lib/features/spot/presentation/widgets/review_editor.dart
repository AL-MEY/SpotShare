import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/loading_button.dart';
import 'package:spotshare/core/widgets/rating_stars.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/rating.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewEditor extends ConsumerStatefulWidget {
  const ReviewEditor({
    super.key,
    required this.spotId,
    this.initial,
    this.onDone,
  });

  final String spotId;
  final SpotReview? initial;
  final VoidCallback? onDone;

  @override
  ConsumerState<ReviewEditor> createState() => _ReviewEditorState();
}

class _ReviewEditorState extends ConsumerState<ReviewEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(text: widget.initial?.text);
  late int _rating = widget.initial?.rating.value ?? 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    if ((value ?? '').trim().length <= SpotReview.maxLength) return null;
    return context.t.spot.reviews.tooLong(max: SpotReview.maxLength);
  }

  void _send(String userId) {
    if (_rating == 0 || !_formKey.currentState!.validate()) return;
    final initial = widget.initial;
    final text = _controller.text.trim();
    // Rien n'a changé : pas d'écriture, sinon l'avis passerait « (modifié) ».
    if (initial != null &&
        initial.rating.value == _rating &&
        initial.text == text) {
      widget.onDone?.call();
      return;
    }
    ref
        .read(saveReviewControllerProvider.notifier)
        .submit(
          () => ref.read(saveReviewProvider)(
            spotId: widget.spotId,
            userId: userId,
            rating: Rating(_rating),
            text: text,
            isNew: initial == null,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spot;
    final theme = context.appTheme;
    final userId = ref.watch(currentUserIdProvider);
    final online = ref.watch(isOnlineNowProvider);
    final sending = ref.watch(saveReviewControllerProvider).isLoading;
    // Les erreurs sont affichées par MyReviewCard, qui reste monté.
    ref.listen(saveReviewControllerProvider, (previous, next) {
      if (next is AsyncData && (previous?.isLoading ?? false)) {
        widget.onDone?.call();
      }
    });
    if (userId == null) return const SizedBox.shrink();

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: theme.spacing.spacingS,
        children: [
          RatingStars(
            value: _rating.toDouble(),
            onChanged: sending ? null : (n) => setState(() => _rating = n),
            semanticLabel: (n) => t.rateTooltip(n: n),
          ),
          TextFormField(
            controller: _controller,
            enabled: !sending,
            minLines: 2,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: t.reviews.messageHint),
            validator: _validate,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            spacing: theme.spacing.spacingS,
            children: [
              if (widget.initial != null)
                TextButton(
                  onPressed: sending ? null : widget.onDone,
                  child: Text(t.reviews.cancel),
                ),
              LoadingButton(
                label: widget.initial == null
                    ? t.reviews.publish
                    : t.reviews.update,
                isLoading: sending,
                onPressed: online && _rating > 0 ? () => _send(userId) : null,
              ),
            ],
          ),
          if (!online)
            Text(t.reviews.offlineAction, style: theme.textStyles.b2),
        ],
      ),
    );
  }
}
