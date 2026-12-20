import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/router/app_redirect.dart';
import 'package:spotshare/core/router/app_router.dart';

void main() {
  late AppRedirect redirect;
  final spot = AppRoutes.spotDetail('abc');

  String? visitor(String location) =>
      redirect(signedIn: false, gate: null, uri: Uri.parse(location));
  String? waiting(String location, String gate) =>
      redirect(signedIn: true, gate: gate, uri: Uri.parse(location));
  String? ready(String location) =>
      redirect(signedIn: true, gate: null, uri: Uri.parse(location));

  setUp(() => redirect = AppRedirect());

  test('un visiteur est renvoyé vers la bienvenue', () {
    expect(visitor(AppRoutes.home), AppRoutes.welcome);
    expect(visitor(AppRoutes.auth), isNull);
  });

  test('sans lien, la connexion mène à l’accueil', () {
    visitor(AppRoutes.home);
    expect(ready(AppRoutes.authPassword), AppRoutes.home);
    expect(ready(AppRoutes.home), isNull);
  });

  test('un lien ouvert par un visiteur est rouvert après la connexion', () {
    expect(visitor(spot), AppRoutes.welcome);
    visitor(AppRoutes.welcome);
    expect(ready(AppRoutes.authPassword), spot);
    expect(ready(spot), isNull);
    expect(ready(AppRoutes.profileLoading), AppRoutes.home);
  });

  test('un lien attend la fin de l’onboarding d’un nouveau compte', () {
    visitor('${AppRoutes.userProfile('u1')}?x=1');
    expect(
      waiting(AppRoutes.authSignUp, AppRoutes.onboardingProfile),
      AppRoutes.onboardingProfile,
    );
    expect(ready(AppRoutes.onboardingProfile), AppRoutes.onboardingTastes);
    expect(ready(AppRoutes.onboardingLocation), isNull);
    expect(ready(AppRoutes.home), '${AppRoutes.userProfile('u1')}?x=1');
  });

  test(
    'démarrage à froid connecté : le lien survit au chargement du profil',
    () {
      expect(waiting(spot, AppRoutes.profileLoading), AppRoutes.profileLoading);
      expect(
        waiting(AppRoutes.profileLoading, AppRoutes.profileLoading),
        isNull,
      );
      expect(ready(AppRoutes.profileLoading), spot);
    },
  );

  test('se déconnecter ne retient pas la page affichée', () {
    expect(ready(AppRoutes.profileSettings), isNull);
    expect(visitor(AppRoutes.profileSettings), AppRoutes.welcome);
    expect(ready(AppRoutes.authPassword), AppRoutes.home);
  });
}
