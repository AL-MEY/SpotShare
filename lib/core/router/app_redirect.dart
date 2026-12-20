import 'package:spotshare/core/router/app_router.dart';

class AppRedirect {
  String? _pending;
  String? _shown;

  static const _notDestinations = {
    AppRoutes.home,
    ...AppRoutes.public,
    AppRoutes.profileLoading,
    AppRoutes.onboardingProfile,
    AppRoutes.onboardingTastes,
    AppRoutes.onboardingLocation,
  };

  String? call({
    required bool signedIn,
    required String? gate,
    required Uri uri,
  }) {
    final path = uri.path;
    final location = uri.toString();
    final target = _target(signedIn, gate, path);
    if (target == null) {
      _shown = location;
    } else if (!_notDestinations.contains(path) && location != _shown) {
      _pending = location;
    }
    return target;
  }

  String? _target(bool signedIn, String? gate, String path) {
    if (!signedIn) {
      return AppRoutes.public.contains(path) ? null : AppRoutes.welcome;
    }
    if (gate != null) return path == gate ? null : gate;
    if (path == AppRoutes.onboardingProfile) return AppRoutes.onboardingTastes;
    final leave =
        AppRoutes.public.contains(path) || path == AppRoutes.profileLoading;
    if (!leave && path != AppRoutes.home) return null;
    final pending = _pending;
    _pending = null;
    return pending ?? (leave ? AppRoutes.home : null);
  }
}
