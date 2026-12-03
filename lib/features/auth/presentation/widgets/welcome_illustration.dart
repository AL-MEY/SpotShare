import 'package:flutter/material.dart';
import 'package:spotshare/core/format/one_decimal.dart';
import 'package:spotshare/core/widgets/spot_category_ui.dart';
import 'package:spotshare/features/auth/presentation/widgets/welcome_spot_card.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Carte illustrée (asset clair ou sombre) et deux spots d'exemple, purement décoratifs.
class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({super.key});

  static const _lightAsset = 'assets/images/welcome_map_light.png';
  static const _darkAsset = 'assets/images/welcome_map_dark.png';

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  dark ? _darkAsset : _lightAsset,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                ),
              ),
              Positioned(
                left: width * 0.38,
                top: height * 0.14,
                child: WelcomeSpotCard(
                  icon: SpotCategory.viewpoint.icon,
                  name: t.welcome.sampleViewpoint,
                  reviews: t.welcome.cardReviews(
                    rating: formatOneDecimal(t, 4.8),
                    n: 41,
                  ),
                ),
              ),
              Positioned(
                left: width * 0.06,
                top: height * 0.38,
                child: WelcomeSpotCard(
                  icon: SpotCategory.cafe.icon,
                  name: t.welcome.sampleCafe,
                  reviews: t.welcome.cardReviews(
                    rating: formatOneDecimal(t, 4.6),
                    n: 28,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
