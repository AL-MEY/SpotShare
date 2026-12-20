import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/providers/share_provider.dart';
import 'package:spotshare/core/router/app_link.dart';
import 'package:spotshare/core/widgets/app_icon_button.dart';
import 'package:spotshare/i18n/strings.g.dart';

class ShareLinkButton extends ConsumerWidget {
  const ShareLinkButton({required this.path, required this.message, super.key});

  final String path;
  final String Function(String url) message;

  void _share(BuildContext context, WidgetRef ref) {
    final url = appLink(ref.read(firebaseProjectIdProvider), path);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    ref.read(shareTextProvider)(message(url.toString()), origin);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppIconButton(
    icon: Icons.ios_share_rounded,
    tooltip: context.t.share.tooltip,
    onPressed: () => _share(context, ref),
  );
}
