import 'package:flutter/material.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot_review.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ReviewTextField extends StatelessWidget {
  const ReviewTextField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final t = context.t.spot.composer;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingXs,
      children: [
        ExcludeSemantics(child: Text(t.story, style: theme.textStyles.l1)),
        Semantics(
          label: t.story,
          child: TextField(
            controller: controller,
            minLines: 3,
            maxLines: 6,
            maxLength: SpotReview.maxLength,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textStyles.b1,
            decoration: InputDecoration(hintText: t.storyHint),
            buildCounter:
                (_, {required currentLength, required isFocused, maxLength}) =>
                    Text(
                      t.counter(n: currentLength, max: SpotReview.maxLength),
                      style: theme.textStyles.b3.copyWith(
                        color: theme.colors.foregroundMuted,
                      ),
                    ),
          ),
        ),
      ],
    );
  }
}
