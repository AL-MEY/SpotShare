import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/discard_draft_dialog.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/editor_section.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_category_selector.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_description_field.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_layout.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_submit.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_location_section.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_media_section.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_tags_field.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_title_field.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Le formulaire, en création ([spot] null) ou en édition.
class SpotEditorForm extends ConsumerStatefulWidget {
  const SpotEditorForm({this.spot, super.key});

  final Spot? spot;

  @override
  ConsumerState<SpotEditorForm> createState() => _SpotEditorFormState();
}

class _SpotEditorFormState extends ConsumerState<SpotEditorForm> {
  final _formKey = GlobalKey<FormState>();
  late final SpotDraft _initial = switch (widget.spot) {
    final spot? => SpotDraft.fromSpot(spot),
    null => const SpotDraft(),
  };
  late final _title = TextEditingController(text: _initial.title);
  late final _description = TextEditingController(text: _initial.description);
  late final _address = TextEditingController(text: _initial.address);

  String? get _spotId => widget.spot?.id;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  // Le brouillon complet : ce que garde le provider, plus le texte des champs.
  SpotDraft _currentDraft() => ref
      .read(spotDraftProvider(_spotId))
      .copyWith(
        title: _title.text,
        description: _description.text,
        address: _address.text,
      );

  void _submit() {
    final isOnline = ref.read(isOnlineProvider).value ?? true;
    // Création hors ligne : le spot est gardé sur l'appareil ; il lui suffit d'une position ou d'une adresse tapée.
    final isQueued = widget.spot == null && !isOnline;
    final fieldsAreValid = _formKey.currentState!.validate();
    final draft = _currentDraft();
    final issues = isQueued
        ? SpotDraftRules.allOffline(draft)
        : SpotDraftRules.all(draft);
    if (!fieldsAreValid || issues.isNotEmpty) {
      ref.read(draftIssuesVisibleProvider(_spotId).notifier).show();
      return;
    }
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    if (isQueued) {
      final queueSpot = ref.read(queueSpotProvider);
      ref.read(queueSpotControllerProvider.notifier).submit(() async {
        await queueSpot(draft, authorId: userId);
      });
      return;
    }
    final spotId = _spotId;
    final createSpot = ref.read(createSpotProvider);
    final updateSpot = ref.read(updateSpotProvider);
    ref.read(spotEditorControllerProvider.notifier).save(() async {
      if (spotId == null) return createSpot(draft, authorId: userId);
      await updateSpot(spotId, draft, authorId: userId);
      return spotId;
    });
  }

  // Création : la fiche remplace le formulaire. Édition : retour à la fiche, déjà dessous.
  void _onSaved(String spotId) {
    if (widget.spot == null) {
      context.pushReplacement(AppRoutes.spotDetail(spotId));
    } else {
      context.pop();
    }
  }

  void _onQueued() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.t.spotEditor.offline.queued)),
    );
    context.pop();
  }

  Future<void> _onPop(bool didPop) async {
    if (didPop) return;
    final isDirty = _currentDraft() != _initial;
    if (isDirty && !await showDiscardDraftDialog(context)) return;
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t.spotEditor;
    final isEditing = widget.spot != null;
    ref.listen(spotEditorControllerProvider, (_, next) {
      switch (next) {
        case AsyncError(:final Failure error):
          showErrorBottomSheet(context, error, onRetry: _submit);
        case AsyncData(:final value?):
          _onSaved(value);
        default:
      }
    });
    ref.listen(queueSpotControllerProvider, (previous, next) {
      if (next case AsyncError(:final Failure error)) {
        showErrorBottomSheet(context, error, onRetry: _submit);
      } else if (previous?.isLoading == true && next is AsyncData) {
        _onQueued();
      }
    });
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _onPop(didPop),
      child: Scaffold(
        appBar: AppBar(title: Text(isEditing ? t.editTitle : t.createTitle)),
        body: SafeArea(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: SpotEditorLayout(
              primary: [
                SpotMediaSection(spotId: _spotId),
                SpotLocationSection(
                  spotId: _spotId,
                  addressController: _address,
                ),
              ],
              secondary: [
                EditorSection(
                  title: t.sections.info,
                  child: Column(
                    children: [
                      SpotTitleField(controller: _title),
                      SpotDescriptionField(controller: _description),
                    ],
                  ),
                ),
                SpotCategorySelector(spotId: _spotId),
                SpotTagsField(spotId: _spotId),
                SpotEditorSubmit(isEditing: isEditing, onSubmit: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
