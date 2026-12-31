import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/core/network/connectivity_provider.dart';
import 'package:spotshare/core/router/app_router.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/confirm_dialog.dart';
import 'package:spotshare/core/widgets/error_bottom_sheet.dart';
import 'package:spotshare/core/widgets/location_picker.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/auth/presentation/providers/auth_providers.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_issue.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_draft_rules.dart';
import 'package:spotshare/features/spot_editor/domain/entities/spot_save_result.dart';
import 'package:spotshare/features/spot_editor/presentation/editor_step.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/pending_spot_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/providers/spot_editor_providers.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_frame.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_editor_step_body.dart';
import 'package:spotshare/features/spot_editor/presentation/widgets/spot_published_overlay.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotEditorForm extends ConsumerStatefulWidget {
  const SpotEditorForm({required this.locationPicker, this.spot, super.key});

  final Spot? spot;
  final LocationPickerBuilder locationPicker;

  @override
  ConsumerState<SpotEditorForm> createState() => _SpotEditorFormState();
}

class _SpotEditorFormState extends ConsumerState<SpotEditorForm> {
  late final SpotDraft _initial = switch (widget.spot) {
    final spot? => SpotDraft.fromSpot(spot),
    null => const SpotDraft(),
  };
  late final _title = TextEditingController(text: _initial.title);
  late final _description = TextEditingController(text: _initial.description);
  late final _address = TextEditingController(text: _initial.address);
  var _step = EditorStep.photos;
  var _forward = true;
  late var _reached = widget.spot == null ? _step : EditorStep.values.last;

  String? get _spotId => widget.spot?.id;

  bool get _isQueued =>
      widget.spot == null && !(ref.read(isOnlineProvider).value ?? true);

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _address.dispose();
    super.dispose();
  }

  SpotDraft _currentDraft() => ref
      .read(spotDraftProvider(_spotId))
      .copyWith(
        title: _title.text,
        description: _description.text,
        address: _address.text,
      );

  Set<SpotDraftIssue> _issues() {
    final draft = _currentDraft();
    return _isQueued
        ? SpotDraftRules.allOffline(draft)
        : SpotDraftRules.all(draft);
  }

  void _goTo(EditorStep step) {
    FocusManager.instance.primaryFocus?.unfocus();
    ref.read(draftIssuesVisibleProvider(_spotId).notifier).hide();
    if (step != _step) AppHaptics.selection();
    setState(() {
      _forward = step.index >= _step.index;
      _step = step;
      if (step.index > _reached.index) _reached = step;
    });
  }

  void _showIssues() =>
      ref.read(draftIssuesVisibleProvider(_spotId).notifier).show();

  void _continue() {
    if (_issues().any((issue) => EditorStep.of(issue) == _step)) {
      AppHaptics.error();
      _showIssues();
      return;
    }
    _goTo(_step.next);
  }

  void _submit() {
    final firstWithIssue = EditorStep.firstWithIssue(_issues());
    if (firstWithIssue != null) {
      if (firstWithIssue != _step) _goTo(firstWithIssue);
      AppHaptics.error();
      _showIssues();
      return;
    }
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final draft = _currentDraft();
    if (_isQueued) {
      final queueSpot = ref.read(queueSpotProvider);
      ref.read(queueSpotControllerProvider.notifier).submit(() async {
        await queueSpot(draft, authorId: userId);
      });
      return;
    }
    final spotId = _spotId;
    final publishSpot = ref.read(publishSpotProvider);
    final updateSpot = ref.read(updateSpotProvider);
    ref.read(spotEditorControllerProvider.notifier).save(() async {
      if (spotId == null) return publishSpot(draft, authorId: userId);
      await updateSpot(spotId, draft, authorId: userId);
      return SpotSaved(spotId);
    });
  }

  Future<void> _onSaved(String spotId) async {
    if (widget.spot != null) {
      AppHaptics.success();
      context.pop();
      return;
    }
    await showSpotPublished(context);
    // `go` : la fiche se pose sur la carte, même si le formulaire a été ouvert depuis un autre onglet.
    if (mounted) context.go(AppRoutes.spotDetail(spotId));
  }

  void _onQueued() {
    AppHaptics.success();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.t.spotEditor.offline.queued)),
    );
    context.pop();
  }

  Future<void> _close() async {
    final isDirty = _currentDraft() != _initial;
    final t = context.t.spotEditor.discard;
    if (isDirty &&
        !await showConfirmDialog(
          context,
          title: t.title,
          message: t.message,
          cancelLabel: t.cancel,
          confirmLabel: t.confirm,
        )) {
      return;
    }
    if (mounted) context.pop();
  }

  void _onPop(bool didPop) {
    if (didPop) return;
    if (_step.isFirst) {
      _close();
    } else {
      _goTo(_step.previous);
    }
  }

  void _listenToSaves() {
    ref.listen(spotEditorControllerProvider, (_, next) {
      switch (next) {
        case AsyncError(:final Failure error):
          showErrorBottomSheet(context, error, onRetry: _submit);
        case AsyncData(value: SpotSaved(:final spotId)):
          _onSaved(spotId);
        case AsyncData(value: SpotQueued()):
          _onQueued();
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
  }

  @override
  Widget build(BuildContext context) {
    _listenToSaves();
    final background = context.appTheme.colors.background;
    final showIssues = ref.watch(draftIssuesVisibleProvider(_spotId));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _onPop(didPop),
      child: StatusBarStyle.forBackground(
        background,
        child: Scaffold(
          backgroundColor: background,
          body: SafeArea(
            child: SpotEditorFrame(
              isEditing: widget.spot != null,
              step: _step,
              reached: _reached,
              onClose: _close,
              onStepSelected: _goTo,
              onBack: () => _goTo(_step.previous),
              onContinue: _continue,
              onSubmit: _submit,
              body: Form(
                autovalidateMode: showIssues
                    ? AutovalidateMode.always
                    : AutovalidateMode.onUserInteraction,
                child: SpotEditorStepBody(
                  step: _step,
                  forward: _forward,
                  spotId: _spotId,
                  title: _title,
                  description: _description,
                  address: _address,
                  locationPicker: widget.locationPicker,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
