import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/app_button.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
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
    final key = widget.reviewKey;
    final text = _controller.text;
    final sending = ref.read(replyControllerProvider(key)).isLoading;
    if (sending && text.trim().isEmpty) return;
    if (!_formKey.currentState!.validate()) return;
    final addReply = ref.read(addReplyProvider);
    ref.read(replyControllerProvider(key).notifier).submit(() async {
      try {
        await addReply(
          spotId: key.spotId,
          reviewId: key.reviewId,
          authorId: userId,
          text: text,
        );
      } on Object {
        if (mounted && _controller.text.isEmpty) _controller.text = text;
        rethrow;
      }
    });
    _formKey.currentState!.reset();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spot;
    final theme = context.appTheme;
    final provider = replyControllerProvider(widget.reviewKey);
    final userId = ref.watch(currentUserIdProvider);
    final online = ref.watch(isOnlineNowProvider);
    ref.listen(provider, (_, next) {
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
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: online
                  ? t.reviews.replyHint
                  : t.reviews.offline.replyHint,
            ),
            validator: _validate,
          ),
          AppButton(label: t.reviews.send, onPressed: () => _send(userId)),
        ],
      ),
    );
  }
}
