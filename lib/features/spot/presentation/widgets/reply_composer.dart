import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/loading_button.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/review_reply.dart';
import 'package:spotshare/features/spot/presentation/providers/spot_providers.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReplyComposer extends ConsumerStatefulWidget {
  const ReplyComposer({super.key, required this.reviewKey});

  final ReviewKey reviewKey;

  @override
  ConsumerState<ReplyComposer> createState() => _ReplyComposerState();
}

class _ReplyComposerState extends ConsumerState<ReplyComposer> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final length = (value ?? '').trim().length;
    final t = context.t.spot.reviews;
    if (length == 0) return t.replyEmpty;
    if (length > ReviewReply.maxLength) {
      return t.tooLong(max: ReviewReply.maxLength);
    }
    return null;
  }

  void _send(String userId) {
    if (!_formKey.currentState!.validate()) return;
    final key = widget.reviewKey;
    ref
        .read(replyControllerProvider(key.reviewId).notifier)
        .submit(
          () => ref.read(addReplyProvider)(
            spotId: key.spotId,
            reviewId: key.reviewId,
            authorId: userId,
            text: _controller.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spot;
    final theme = context.appTheme;
    final provider = replyControllerProvider(widget.reviewKey.reviewId);
    final userId = ref.watch(currentUserIdProvider);
    final online = ref.watch(isOnlineProvider).value ?? true;
    final sending = ref.watch(provider).isLoading;
    ref.listen(provider, (previous, next) {
      if (next is AsyncData && (previous?.isLoading ?? false)) {
        // reset vide aussi l'erreur de validation affichée.
        _formKey.currentState?.reset();
      }
      final error = next.error;
      if (error is Failure) showErrorBottomSheet(context, error);
    });
    if (userId == null) return const SizedBox.shrink();

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: theme.spacing.spacingS,
        children: [
          TextFormField(
            controller: _controller,
            enabled: online && !sending,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: online ? t.reviews.replyHint : t.offline,
            ),
            validator: _validate,
          ),
          LoadingButton(
            label: t.reviews.send,
            isLoading: sending,
            onPressed: online ? () => _send(userId) : null,
          ),
        ],
      ),
    );
  }
}
