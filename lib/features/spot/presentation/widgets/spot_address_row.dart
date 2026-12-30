import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:spotshare/core/feedback/app_haptics.dart';
import 'package:spotshare/features/spot/presentation/widgets/spot_place_row.dart';
import 'package:spotshare/i18n/strings.g.dart';

class SpotAddressRow extends StatelessWidget {
  const SpotAddressRow({super.key, required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    final t = context.t.spot;
    return SpotPlaceRow(
      icon: Icons.place_outlined,
      title: address,
      trailing: IconButton(
        tooltip: t.copyAddress,
        icon: const Icon(Icons.copy_rounded),
        onPressed: AppHaptics.withTap(() async {
          final messenger = ScaffoldMessenger.of(context);
          await Clipboard.setData(ClipboardData(text: address));
          messenger.showSnackBar(SnackBar(content: Text(t.addressCopied)));
        }),
      ),
    );
  }
}
