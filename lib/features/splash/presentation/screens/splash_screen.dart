import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../navigation/main_navigation.dart';

const String _logoAsset = 'assets/images/logo.png';

/// One startup task shown on the splash screen.
class _BootStep {
  const _BootStep(this.label, this.task);

  final String label;
  final Future<void> Function() task;
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  /// Minimum time on screen so the intro sequence can play out in full.
  static const Duration _minDisplay = Duration(milliseconds: 3400);

  /// One-shot logo intro: ring draws in -> logo flips in -> light burst.
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: 2000.ms,
  );

  /// Comet orbiting the logo.
  late final AnimationController _orbit = AnimationController(
    vsync: this,
    duration: 3200.ms,
  );

  /// Pulse rings + logo "breathing".
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: 2600.ms,
  );

  /// Background glows and the connected-nodes network.
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  /// Exit: content zooms toward the viewer and fades, with a light bloom.
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: 650.ms,
  );

  // TODO: Replace these placeholders with your real startup work
  // (e.g. Hive/SharedPreferences init, auth token check, remote config,
  // offline cache warm-up). Progress and status text follow these steps.
  late final List<_BootStep> _steps = [
    _BootStep('Securing session', () => Future.delayed(400.ms)),
    _BootStep('Syncing field data', () => Future.delayed(500.ms)),
    _BootStep('Preparing dashboard', () => Future.delayed(400.ms)),
  ];

  int _completed = 0;
  String _status = 'Starting up';
  bool _failed = false;
  bool _navigated = false;
  bool _introScheduled = false;
  bool _reduceMotion = false;

  double get _progress =>
      _steps.isEmpty ? 1 : (_completed / _steps.length).clamp(0.0, 1.0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Respect the OS "reduce motion" / "remove animations" setting.
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _intro.value = 1;
      _orbit.stop();
      _pulse.stop();
      _ambient.stop();
    } else {
      if (!_orbit.isAnimating) _orbit.repeat();
      if (!_pulse.isAnimating) _pulse.repeat();
      if (!_ambient.isAnimating) _ambient.repeat();
    }

    // Decode the logo first so it never pops in mid-animation.
    if (!_introScheduled) {
      _introScheduled = true;
      precacheImage(const AssetImage(_logoAsset), context).whenComplete(() {
        if (mounted && !_reduceMotion) _intro.forward();
      });
    }
  }

  Future<void> _bootstrap() async {
    final minDelay = Future<void>.delayed(_minDisplay);

    try {
      for (final step in _steps) {
        if (!mounted) return;
        setState(() => _status = step.label);
        await step.task();
        if (!mounted) return;
        setState(() => _completed++);
      }

      await minDelay;
      if (!mounted) return;
      setState(() => _status = 'Ready');
      await Future<void>.delayed(350.ms);
      await _navigateToHome();
    } catch (error, stackTrace) {
      debugPrint('Splash bootstrap failed: $error\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _failed = true;
        _status = 'We couldn\'t finish setting up';
      });
    }
  }

  void _retry() {
    setState(() {
      _failed = false;
      _completed = 0;
      _status = 'Retrying';
    });
    _bootstrap();
  }

  Future<void> _navigateToHome() async {
    if (!mounted || _navigated) return;
    _navigated = true;

    if (!_reduceMotion) await _exit.forward();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: 600.ms,
        pageBuilder: (context, animation, secondaryAnimation) =>
            const MainNavigation(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.94, end: 1).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _intro.dispose();
    _orbit.dispose();
    _pulse.dispose();
    _ambient.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.primaryDark,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.primaryDark,
        body: Stack(
          fit: StackFit.expand,
          children: [
            // 1. Base gradient
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                    AppColors.primaryLight,
                  ],
                  stops: [0, 0.55, 1],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),

            // 2. Drifting glows
            RepaintBoundary(
              child: CustomPaint(painter: _AmbientGlowPainter(_ambient)),
            ),

            // 3. Connected-nodes network with data pulses ("field connect")
            RepaintBoundary(
              child: CustomPaint(painter: _NetworkPainter(_ambient)),
            ).animate().fadeIn(delay: 300.ms, duration: 1600.ms),

            // 4. Vignette for depth
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 1.2,
                  colors: [Colors.transparent, Color(0x66000000)],
                ),
              ),
            ),

            // 5. Content (zooms + fades on exit)
            AnimatedBuilder(
              animation: _exit,
              builder: (context, child) {
                final t = Curves.easeInCubic.transform(_exit.value);
                return Opacity(
                  opacity: 1 - t,
                  child: Transform.scale(scale: 1 + 0.14 * t, child: child),
                );
              },
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            children: [
                              const Spacer(flex: 3),
                              _AnimatedLogo(
                                intro: _intro,
                                orbit: _orbit,
                                pulse: _pulse,
                                reduceMotion: _reduceMotion,
                              ),
                              const SizedBox(height: 30),
                              const _Wordmark(),
                              const Spacer(flex: 2),
                              _buildProgressSection(),
                              const SizedBox(height: 40),
                              _buildFooter(),
                              const SizedBox(height: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // 6. Exit light bloom
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _exit,
                builder: (context, _) {
                  final t = _exit.value;
                  if (t == 0) return const SizedBox.shrink();
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, -0.3),
                        radius: 0.2 + 1.4 * Curves.easeOut.transform(t),
                        colors: [
                          AppColors.secondary.withAlpha(
                            (110 * math.sin(math.pi * t)).round(),
                          ),
                          AppColors.secondary.withAlpha(0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    return AnimatedSwitcher(
          duration: 350.ms,
          child: _failed ? _buildError() : _buildProgress(),
        )
        .animate()
        .fadeIn(delay: 2000.ms, duration: 600.ms)
        .slideY(
          begin: 0.4,
          end: 0,
          delay: 2000.ms,
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildProgress() {
    return TweenAnimationBuilder<double>(
      key: const ValueKey('progress'),
      tween: Tween<double>(end: _progress),
      duration: 600.ms,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _GlowProgressBar(value: value),
          const SizedBox(height: 14),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StatusText(_status),
              const SizedBox(width: 8),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Column(
      key: const ValueKey('error'),
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.wifi_off_rounded, color: Colors.white70, size: 22),
        const SizedBox(height: 10),
        Text(
          _status,
          style: const TextStyle(fontSize: 13, color: Colors.white70),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _retry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Try again'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.secondary,
            side: BorderSide(color: AppColors.secondary.withAlpha(160)),
            shape: const StadiumBorder(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
        ),
      ],
    ).animate().shakeX(hz: 4, amount: 4, duration: 400.ms);
  }

  Widget _buildFooter() {
    return const Text(
      'Version ${AppConstants.appVersion}',
      style: TextStyle(color: Colors.white38, fontSize: 11, letterSpacing: 1.2),
    ).animate().fadeIn(delay: 2300.ms, duration: 600.ms);
  }
}

// ---------------------------------------------------------------------------
// Logo
// ---------------------------------------------------------------------------

/// Intro timeline (as fractions of [intro]):
///   0.00–0.50  orbit track draws itself around the logo
///   0.15–0.65  logo flips in (3D) and pops to size
///   0.40–0.75  comet + dashed ring fade in and start orbiting
///   0.50–0.90  light burst: shockwave ring + glow flash
///   0.70–1.00  pulse rings and breathing settle in
class _AnimatedLogo extends StatelessWidget {
  const _AnimatedLogo({
    required this.intro,
    required this.orbit,
    required this.pulse,
    required this.reduceMotion,
  });

  final Animation<double> intro;
  final Animation<double> orbit;
  final Animation<double> pulse;
  final bool reduceMotion;

  static const double _area = 230;
  static const double _badge = 124;

  static double _bell(double t) => t <= 0 || t >= 1 ? 0 : math.sin(math.pi * t);

  @override
  Widget build(BuildContext context) {
    final introAndPulse = Listenable.merge([intro, pulse]);

    Widget badge = Container(
      width: _badge,
      height: _badge,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withAlpha(52), Colors.white.withAlpha(12)],
        ),
        border: Border.all(
          color: AppColors.secondary.withAlpha(180),
          width: 1.4,
        ),
      ),
      child: Image.asset(
        _logoAsset,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Strelema logo',
        // Falls back to an icon if the asset is missing or misnamed.
        errorBuilder: (context, error, stackTrace) => const Icon(
          Icons.analytics_outlined,
          color: AppColors.secondary,
          size: 56,
        ),
      ),
    );

    // A sheen of light sweeps across the logo every few seconds.
    if (!reduceMotion) {
      badge = badge
          .animate(onPlay: (controller) => controller.repeat())
          .shimmer(
            delay: 2400.ms,
            duration: 1300.ms,
            color: Colors.white.withAlpha(110),
          );
    }

    return SizedBox.square(
      dimension: _area,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulse rings + shockwave
          AnimatedBuilder(
            animation: introAndPulse,
            builder: (context, _) {
              final v = intro.value;
              final settle = const Interval(0.7, 1).transform(v);
              final burst = const Interval(0.5, 0.9).transform(v);

              return Stack(
                alignment: Alignment.center,
                children: [
                  if (settle > 0 && !reduceMotion)
                    for (final offset in const [0.0, 0.5])
                      _pulseRing((pulse.value + offset) % 1, settle),
                  if (burst > 0 && burst < 1) _shockwave(burst),
                ],
              );
            },
          ),

          // Orbit track, dashed ring and comet
          RepaintBoundary(
            child: CustomPaint(
              size: const Size.square(_area),
              painter: _OrbitPainter(intro: intro, orbit: orbit),
            ),
          ),

          // Glow + 3D flip-in badge
          AnimatedBuilder(
            animation: introAndPulse,
            child: badge,
            builder: (context, child) {
              final v = intro.value;
              final flip = Curves.easeOutCubic.transform(
                const Interval(0.15, 0.6).transform(v),
              );
              final pop = Curves.easeOutBack.transform(
                const Interval(0.15, 0.65).transform(v),
              );
              final fade = Curves.easeOut.transform(
                const Interval(0.15, 0.4).transform(v),
              );
              final flash = _bell(const Interval(0.5, 0.9).transform(v));
              final settle = const Interval(0.7, 1).transform(v);
              final breathe = reduceMotion
                  ? 0.0
                  : math.sin(pulse.value * 2 * math.pi);

              final scale = (0.4 + 0.6 * pop) * (1 + 0.025 * breathe * settle);

              return Stack(
                alignment: Alignment.center,
                children: [
                  // Glow
                  Opacity(
                    opacity: fade,
                    child: Container(
                      width: _badge,
                      height: _badge,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.secondary.withAlpha(
                              (70 + 120 * flash + 20 * breathe * settle)
                                  .round()
                                  .clamp(0, 255),
                            ),
                            blurRadius: 40 + 36 * flash,
                            spreadRadius: 2 + 10 * flash,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Badge
                  Opacity(
                    opacity: fade,
                    child: Transform.scale(
                      scale: scale,
                      child: Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, 0.0015)
                          ..rotateX((1 - flip) * 0.35)
                          ..rotateY((1 - flip) * math.pi / 2),
                        child: child,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _pulseRing(double t, double strength) {
    final size = _badge + (_area - _badge) * Curves.easeOut.transform(t);
    return Opacity(
      opacity: ((1 - t) * 0.4 * strength).clamp(0.0, 1.0),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.secondary, width: 1),
        ),
      ),
    );
  }

  Widget _shockwave(double t) {
    final eased = Curves.easeOutCubic.transform(t);
    final size = _badge + (_area - _badge) * eased;
    return Opacity(
      opacity: (1 - t).clamp(0.0, 1.0),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withAlpha(220),
            width: 0.5 + 2.5 * (1 - t),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.secondary.withAlpha(120),
              blurRadius: 18,
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws the orbit track, a counter-rotating dashed ring and a glowing comet.
class _OrbitPainter extends CustomPainter {
  _OrbitPainter({required this.intro, required this.orbit})
    : super(repaint: Listenable.merge([intro, orbit]));

  final Animation<double> intro;
  final Animation<double> orbit;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 16;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final v = intro.value;
    final draw = Curves.easeInOutCubic.transform(
      const Interval(0, 0.5).transform(v),
    );
    final reveal = Curves.easeOut.transform(
      const Interval(0.4, 0.75).transform(v),
    );

    // Track draws itself clockwise from the top.
    if (draw > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * draw,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = Colors.white.withAlpha(45),
      );
    }

    if (reveal <= 0) return;

    // Dashed inner ring, rotating the opposite way at half speed.
    // (A half-turn is a whole number of dashes, so the loop is seamless.)
    const dashCount = 36;
    const dashStep = 2 * math.pi / dashCount;
    final dashRect = Rect.fromCircle(center: center, radius: radius - 12);
    final dashPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = AppColors.secondary.withAlpha((80 * reveal).round());
    final dashRotation = -orbit.value * math.pi;
    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(
        dashRect,
        dashRotation + i * dashStep,
        0.05,
        false,
        dashPaint,
      );
    }

    // Comet with a fading tail.
    final start = -math.pi / 2 + orbit.value * 2 * math.pi;
    const length = math.pi * 0.75;
    canvas.drawArc(
      rect,
      start,
      length,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..shader = SweepGradient(
          endAngle: length,
          colors: [
            AppColors.secondary.withAlpha(0),
            AppColors.secondary.withAlpha((255 * reveal).round()),
          ],
          transform: GradientRotation(start),
        ).createShader(rect),
    );

    // Glowing comet head.
    final headAngle = start + length;
    final head =
        center + Offset(math.cos(headAngle), math.sin(headAngle)) * radius;
    canvas.drawCircle(
      head,
      8,
      Paint()
        ..color = AppColors.secondary.withAlpha((140 * reveal).round())
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    canvas.drawCircle(
      head,
      2.8,
      Paint()..color = Colors.white.withAlpha((255 * reveal).round()),
    );
  }

  @override
  bool shouldRepaint(_OrbitPainter oldDelegate) =>
      oldDelegate.intro != intro || oldDelegate.orbit != orbit;
}

// ---------------------------------------------------------------------------
// Wordmark
// ---------------------------------------------------------------------------

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  static const String _title = 'STRELEMA';

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Letters rise in one by one, coming into focus from a blur,
        // then a sheen sweeps across the whole word.
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < _title.length; i++)
              Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3.5),
                    child: Text(
                      _title[i],
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                  )
                  .animate(delay: (1000 + i * 70).ms)
                  .fadeIn(duration: 450.ms)
                  .slideY(
                    begin: 0.8,
                    end: 0,
                    duration: 600.ms,
                    curve: Curves.easeOutBack,
                  )
                  .blurXY(begin: 10, end: 0, duration: 450.ms),
          ],
        ).animate().shimmer(
          delay: 2000.ms,
          duration: 1500.ms,
          color: AppColors.secondary.withAlpha(220),
        ),

        const SizedBox(height: 14),

        // Subtitle framed by two lines that grow outward.
        Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _accentLine(alignment: Alignment.centerRight),
                const SizedBox(width: 12),
                const Text(
                  'FIELD CONNECT',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.secondary,
                    letterSpacing: 4.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                _accentLine(alignment: Alignment.centerLeft),
              ],
            )
            .animate()
            .fadeIn(delay: 1500.ms, duration: 600.ms)
            .custom(
              delay: 1500.ms,
              duration: 900.ms,
              curve: Curves.easeOutExpo,
              builder: (context, value, child) =>
                  Transform.scale(scaleX: 1.15 - 0.15 * value, child: child),
            ),

        const SizedBox(height: 22),

        const Text(
              'Connecting citizens.\nEmpowering leadership.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.7,
                color: Colors.white70,
                letterSpacing: 0.3,
              ),
            )
            .animate()
            .fadeIn(delay: 1750.ms, duration: 700.ms)
            .slideY(
              begin: 0.3,
              end: 0,
              delay: 1750.ms,
              duration: 700.ms,
              curve: Curves.easeOutCubic,
            ),
      ],
    );
  }

  Widget _accentLine({required Alignment alignment}) {
    return Container(
      width: 28,
      height: 1.2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: alignment == Alignment.centerRight
              ? Alignment.centerLeft
              : Alignment.centerRight,
          end: alignment,
          colors: [AppColors.secondary.withAlpha(0), AppColors.secondary],
        ),
      ),
    ).animate().scaleX(
      begin: 0,
      end: 1,
      alignment: alignment,
      delay: 1600.ms,
      duration: 700.ms,
      curve: Curves.easeOutCubic,
    );
  }
}

// ---------------------------------------------------------------------------
// Progress
// ---------------------------------------------------------------------------

class _GlowProgressBar extends StatelessWidget {
  const _GlowProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 4,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(25),
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0.0, 1.0),
        child:
            Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    gradient: LinearGradient(
                      colors: [
                        AppColors.secondary.withAlpha(150),
                        AppColors.secondary,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.secondary.withAlpha(140),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                )
                // Light travelling along the filled part of the bar.
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 1400.ms, color: Colors.white.withAlpha(160)),
      ),
    );
  }
}

class _StatusText extends StatelessWidget {
  const _StatusText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: 300.ms,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      child: Text(
        text,
        key: ValueKey(text),
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white60,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Background painters
// ---------------------------------------------------------------------------

/// Large soft glows that drift slowly on looping paths.
class _AmbientGlowPainter extends CustomPainter {
  _AmbientGlowPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 2 * math.pi;
    final base = size.shortestSide;

    _glow(
      canvas,
      Offset(
        size.width * (0.85 + 0.06 * math.sin(t)),
        size.height * (0.12 + 0.04 * math.cos(t)),
      ),
      base * 0.7,
      AppColors.secondary.withAlpha(45),
    );
    _glow(
      canvas,
      Offset(
        size.width * (0.1 + 0.08 * math.cos(t)),
        size.height * (0.9 + 0.03 * math.sin(t)),
      ),
      base * 0.8,
      AppColors.primaryLight.withAlpha(110),
    );
    _glow(
      canvas,
      Offset(
        size.width * (0.5 + 0.1 * math.sin(t + math.pi / 2)),
        size.height * (0.4 + 0.05 * math.cos(t * 2)),
      ),
      base * 0.55,
      Colors.white.withAlpha(12),
    );
  }

  void _glow(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, color.withAlpha(0)])
          .createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_AmbientGlowPainter oldDelegate) =>
      oldDelegate.animation != animation;
}

class _Node {
  const _Node({
    required this.x,
    required this.y,
    required this.ampX,
    required this.ampY,
    required this.freqX,
    required this.freqY,
    required this.phase,
    required this.radius,
    required this.accent,
  });

  final double x, y, ampX, ampY, phase, radius;
  final int freqX, freqY;
  final bool accent;
}

/// Drifting nodes joined by lines when close, with light pulses travelling
/// along some of the links: a "connected field" motif.
class _NetworkPainter extends CustomPainter {
  _NetworkPainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  static final List<_Node> _nodes = _generateNodes();

  static List<_Node> _generateNodes() {
    final random = math.Random(42);
    return List.generate(26, (_) {
      return _Node(
        x: random.nextDouble(),
        y: random.nextDouble(),
        ampX: 0.02 + random.nextDouble() * 0.05,
        ampY: 0.02 + random.nextDouble() * 0.04,
        // Whole-number frequencies keep the loop seamless.
        freqX: 1 + random.nextInt(2),
        freqY: 1 + random.nextInt(2),
        phase: random.nextDouble() * 2 * math.pi,
        radius: 1 + random.nextDouble() * 1.6,
        accent: random.nextDouble() < 0.25,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 2 * math.pi;
    final points = [
      for (final n in _nodes)
        Offset(
          (n.x + n.ampX * math.sin(t * n.freqX + n.phase)) * size.width,
          (n.y + n.ampY * math.cos(t * n.freqY + n.phase)) * size.height,
        ),
    ];

    final maxDistance = size.shortestSide * 0.3;
    final linePaint = Paint()..strokeWidth = 0.7;
    final pulsePaint = Paint()
      ..color = AppColors.secondary.withAlpha(200)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    for (var i = 0; i < points.length; i++) {
      for (var j = i + 1; j < points.length; j++) {
        final distance = (points[i] - points[j]).distance;
        if (distance > maxDistance) continue;

        final strength = 1 - distance / maxDistance;
        linePaint.color = Colors.white.withAlpha((strength * 40).round());
        canvas.drawLine(points[i], points[j], linePaint);

        // Data pulse along roughly one in seven links.
        if ((i + j) % 7 == 0) {
          final progress = (animation.value * 6 + i * 0.13) % 1;
          final pulse = Offset.lerp(points[i], points[j], progress)!;
          canvas.drawCircle(pulse, 1.8 * strength + 0.6, pulsePaint);
        }
      }
    }

    for (var i = 0; i < points.length; i++) {
      final node = _nodes[i];
      if (node.accent) {
        canvas.drawCircle(
          points[i],
          node.radius * 4,
          Paint()..color = AppColors.secondary.withAlpha(30),
        );
      }
      canvas.drawCircle(
        points[i],
        node.radius,
        Paint()
          ..color = node.accent
              ? AppColors.secondary.withAlpha(170)
              : Colors.white.withAlpha(90),
      );
    }
  }

  @override
  bool shouldRepaint(_NetworkPainter oldDelegate) =>
      oldDelegate.animation != animation;
}
