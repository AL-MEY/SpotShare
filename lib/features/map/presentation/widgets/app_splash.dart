import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/status_bar_style.dart';
import 'package:spotshare/features/map/presentation/providers/startup_ready_provider.dart';
import 'package:spotshare/features/map/presentation/widgets/splash_pin.dart';
import 'package:spotshare/i18n/strings.g.dart';

// Écran de démarrage posé par-dessus l'app : [child] se construit et charge ses données dessous.
class AppSplash extends ConsumerStatefulWidget {
  const AppSplash({required this.child, super.key});

  // Sans réseau ou sans position, on n'attend pas plus longtemps.
  static const maxDuration = Duration(seconds: 4);

  final Widget child;

  @override
  ConsumerState<AppSplash> createState() => _AppSplashState();
}

class _AppSplashState extends ConsumerState<AppSplash>
    with TickerProviderStateMixin {
  late final _drop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  late final _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  late final _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  late final Timer _timeout;
  late final ProviderSubscription<bool> _ready;
  bool _introDone = false;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _timeout = Timer(AppSplash.maxDuration, _close);
    _ready = ref.listenManual(startupReadyProvider, (_, _) => _closeIfReady());
    _drop.forward().then((_) => _playWave());
  }

  void _playWave() {
    _wave.forward(from: 0).then((_) {
      _introDone = true;
      _closeIfReady();
      if (!_exit.isAnimating) _playWave();
    });
  }

  void _closeIfReady() {
    if (_introDone && _ready.read()) _close();
  }

  void _close() {
    if (_closed || _exit.isAnimating) return;
    _timeout.cancel();
    _exit.forward().then((_) {
      _ready.close();
      _wave.stop();
      setState(() => _closed = true);
    });
  }

  @override
  void dispose() {
    _timeout.cancel();
    _drop.dispose();
    _wave.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final background = context.appTheme.colors.mapLand;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (!_closed)
          BlockSemantics(
            child: FadeTransition(
              opacity: ReverseAnimation(_exit),
              child: StatusBarStyle.forBackground(
                background,
                child: ColoredBox(
                  color: background,
                  child: Semantics(
                    label: context.t.app.title,
                    child: Center(
                      child: SplashPin(
                        drop: reduceMotion ? kAlwaysCompleteAnimation : _drop,
                        wave: reduceMotion ? kAlwaysCompleteAnimation : _wave,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
