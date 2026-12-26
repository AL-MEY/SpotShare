import 'package:flutter/material.dart';
import 'package:spotshare/core/widgets/notice_pill.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Affiché par la carte, le feed et le profil quand isOnlineNowProvider est faux.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    // liveRegion : le lecteur d'écran annonce la perte du réseau.
    return Semantics(
      liveRegion: true,
      child: NoticePill(icon: Icons.wifi_off, label: context.t.network.offline),
    );
  }
}
