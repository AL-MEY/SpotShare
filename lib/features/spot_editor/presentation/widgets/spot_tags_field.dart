import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/presentation/pill_input_decoration.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/tag_chip.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotTagsField extends ConsumerStatefulWidget {
  const SpotTagsField({required this.spotId, super.key});

  final String? spotId;

  @override
  ConsumerState<SpotTagsField> createState() => _SpotTagsFieldState();
}

class _SpotTagsFieldState extends ConsumerState<SpotTagsField> {
  // Texte en cours de saisie : état visuel local, le tag validé part dans le brouillon.
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add() {
    final draft = ref.read(spotDraftProvider(widget.spotId).notifier);
    if (draft.addTag(_input.text)) _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor;
    final theme = context.appTheme;
    final tags = ref.watch(
      spotDraftProvider(widget.spotId).select((draft) => draft.tags),
    );
    final isFull = tags.length >= Spot.maxTags;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: theme.spacing.spacingS,
      children: [
        Semantics(
          label: t.tags.hint,
          child: TextField(
            controller: _input,
            enabled: !isFull,
            maxLength: Spot.tagMaxLength,
            style: theme.textStyles.b1,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            decoration: pillInputDecoration(
              context,
              hintText: isFull
                  ? t.issues.tooManyTags(max: Spot.maxTags)
                  : t.tags.hint,
              prefixIcon: Center(
                widthFactor: 1,
                child: Text(
                  '#',
                  style: theme.textStyles.b1.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colors.foregroundMuted,
                  ),
                ),
              ),
              suffixIcon: Padding(
                padding: EdgeInsets.all(theme.spacing.spacing2xs),
                child: IconButton.filled(
                  icon: const Icon(Icons.add),
                  tooltip: t.tags.add,
                  onPressed: AppHaptics.withTap(isFull ? null : _add),
                ),
              ),
            ),
          ),
        ),
        if (tags.isNotEmpty)
          Wrap(
            spacing: theme.spacing.spacingXs,
            runSpacing: theme.spacing.spacingXs,
            children: [
              for (final tag in tags)
                TagChip(
                  tag: tag,
                  onRemove: () => ref
                      .read(spotDraftProvider(widget.spotId).notifier)
                      .removeTag(tag),
                ),
            ],
          ),
      ],
    );
  }
}
