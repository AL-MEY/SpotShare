import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_section.dart';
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
    return EditorSection(
      title: t.sections.tags,
      trailing: t.tags.counter(count: tags.length, max: Spot.maxTags),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: theme.spacing.spacingXs,
        children: [
          TextField(
            controller: _input,
            enabled: !isFull,
            maxLength: Spot.tagMaxLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            decoration: InputDecoration(
              hintText: t.tags.hint,
              prefixText: '#',
              suffixIcon: IconButton(
                icon: const Icon(Icons.add),
                tooltip: t.tags.add,
                onPressed: isFull ? null : _add,
              ),
            ),
          ),
          Wrap(
            spacing: theme.spacing.spacingXs,
            children: [
              for (final tag in tags)
                InputChip(
                  label: Text('#$tag'),
                  deleteButtonTooltipMessage: t.tags.remove(tag: tag),
                  onDeleted: () => ref
                      .read(spotDraftProvider(widget.spotId).notifier)
                      .removeTag(tag),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
