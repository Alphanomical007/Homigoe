import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

enum RevealDirection { centerOut, leftToRight, rightToLeft }

class DecryptSplash extends StatefulWidget {
  const DecryptSplash({
    super.key,
    this.text = 'HOMIGOE',
    this.onComplete,
    this.dropDuration = const Duration(milliseconds: 700),
    this.bounceDuration = const Duration(milliseconds: 180),
    this.scrambleInterval = const Duration(milliseconds: 70),
    this.revealDirection = RevealDirection.centerOut,
    this.reduceMotion = true,
    this.backgroundColor = const Color(0xFFFFFFFF),
    this.pillColor = const Color(0xFF1590FF),
    this.pillHighlightColor = const Color(0xFF49A9FF),
    this.textColor = const ui.Color.fromARGB(255, 38, 64, 159),
    this.scrambleColor = const ui.Color.fromARGB(255, 59, 139, 236),
    this.holdDuration = const Duration(milliseconds: 200),
    this.enableHaptics = true,
    this.dropDistance = 120,
  });

  final String text;
  final VoidCallback? onComplete;
  final Duration dropDuration;
  final Duration bounceDuration;
  final Duration scrambleInterval;
  final RevealDirection revealDirection;
  final bool reduceMotion;
  final Color backgroundColor;
  final Color pillColor;
  final Color pillHighlightColor;
  final Color textColor;
  final Color scrambleColor;
  final Duration holdDuration;
  final bool enableHaptics;
  final double dropDistance;

  @override
  State<DecryptSplash> createState() => _DecryptSplashState();
}

class _DecryptSplashState extends State<DecryptSplash>
    with TickerProviderStateMixin {
  static const _glyphPool = 'HOMIGOEXYZABCUVW'; // Expanded pool for better scramble effect
  static const Duration _settleDuration = Duration(milliseconds: 250);
  static const Duration _fallbackTimeout = Duration(seconds: 6);
  static const Duration _scrambleLeadIn = Duration(milliseconds: 260);
  static const double _pillWidth = 64;
  static const double _pillHeight = 28;
  static const double _shadowBaseBlur = 12;
  static const double _shadowMaxBlur = 24;

  final Random _random = Random();

  late final AnimationController _dropController;
  late final AnimationController _bounceController;
  late final AnimationController _morphController;
  late final AnimationController _exitController;

  late final Animation<double> _dropCurve;
  late final Animation<double> _bounceCurve;
  late final Animation<double> _morphScale;
  late final Animation<double> _morphStretch;
  late final TweenSequence<double> _bounceOffset;
  late final Animation<double> _exitOpacity;
  late final Animation<double> _exitLift;

  late final List<String> _resolvedGlyphs;
  late List<String> _currentGlyphs;
  late final List<bool> _revealed;
  late final List<int> _glyphChurn;
  late final List<int> _revealOrder;

  late final List<AnimationController> _letterBounceControllers;
  late final List<Animation<double>> _letterBounceAnimations;

  Timer? _fallbackTimer;
  Ticker? _scrambleTicker;
  bool _completed = false;
  bool _startedScramble = false;
  int _nextRevealIndex = 0;
  int _lastGlyphBucket = -1;

  @override
  void initState() {
    super.initState();

    _resolvedGlyphs = widget.text.split('');
    _currentGlyphs = List<String>.filled(widget.text.length, '');
    _revealed = List<bool>.filled(widget.text.length, false);
    _glyphChurn = List<int>.filled(widget.text.length, 0);
    _revealOrder = _buildRevealOrder(widget.text.length, widget.revealDirection);

    _dropController = AnimationController(
      vsync: this,
      duration: widget.dropDuration,
    );
    _bounceController = AnimationController(
      vsync: this,
      duration: widget.bounceDuration + _settleDuration,
    );
    _morphController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );

    // Individual letter bounce controllers
    _letterBounceControllers = List.generate(
      widget.text.length,
      (index) => AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 400),
      ),
    );

    _letterBounceAnimations = _letterBounceControllers.map((controller) {
      return TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween<double>(begin: 0, end: -15)
              .chain(CurveTween(curve: Curves.easeOutQuad)),
          weight: 40,
        ),
        TweenSequenceItem(
          tween: Tween<double>(begin: -15, end: 0)
              .chain(CurveTween(curve: Curves.bounceOut)),
          weight: 60,
        ),
      ]).animate(controller);
    }).toList();

    _dropCurve = CurvedAnimation(
      parent: _dropController,
      curve: Curves.easeOutCubic,
    );
    _bounceCurve = CurvedAnimation(
      parent: _bounceController,
      curve: Curves.easeOutBack,
    );
    _morphStretch = CurvedAnimation(
      parent: _morphController,
      curve: Curves.easeInOutCubic,
    );
    _morphScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.06, end: 1)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 60,
      ),
    ]).animate(_morphController);

    _bounceOffset = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0, end: -10).chain(
          CurveTween(curve: Curves.easeOutCubic),
        ),
        weight: widget.bounceDuration.inMilliseconds.toDouble(),
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -14, end: 0).chain(
          CurveTween(curve: Curves.easeOut),
        ),
        weight: _settleDuration.inMilliseconds.toDouble(),
      ),
    ]);

    _exitOpacity = CurvedAnimation(
      parent: _exitController,
      curve: Curves.easeInOut,
    );
    _exitLift = Tween<double>(begin: 0, end: -12).animate(
      CurvedAnimation(parent: _exitController, curve: Curves.easeInOutCubic),
    );

    _dropController.addListener(_scheduleRebuild);
    _bounceController.addListener(_scheduleRebuild);
    _morphController.addListener(_scheduleRebuild);
    _exitController.addListener(_scheduleRebuild);
    
    for (var controller in _letterBounceControllers) {
      controller.addListener(_scheduleRebuild);
    }

    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final media = MediaQuery.maybeOf(context);
      if (widget.reduceMotion && media != null &&
          (media.disableAnimations || media.accessibleNavigation)) {
        _completeInstantly();
        return;
      }
      _seedGlyphs();
      _startSequence();
    });
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _scrambleTicker?.dispose();
    _dropController.dispose();
    _bounceController.dispose();
    _morphController.dispose();
    _exitController.dispose();
    for (var controller in _letterBounceControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _scheduleRebuild() {
    if (mounted) {
      setState(() {});
    }
  }

  void _startSequence() {
    _fallbackTimer = Timer(_fallbackTimeout, _completeOnce);
    _dropController.forward().whenComplete(() {
      if (!mounted) return;
      _maybeHapticMedium();
      _startMorph();
      _bounceController.forward();
    });
  }

  void _startMorph() {
    if (_morphController.isAnimating || _morphController.isCompleted) {
      return;
    }
    _morphController.forward();
    _beginScramble();
  }

  void _beginScramble() {
    if (_startedScramble) {
      return;
    }
    _startedScramble = true;
    _scrambleTicker?.dispose();
    _scrambleTicker = createTicker(_handleScrambleTick)..start();
  }

  void _handleScrambleTick(Duration elapsed) {
    if (!mounted) {
      _scrambleTicker?.stop();
      return;
    }

    final bucket = elapsed.inMilliseconds ~/ 40;
    var needsRebuild = false;

    final revealThresholdMs = widget.scrambleInterval.inMilliseconds;
    while (_nextRevealIndex < _revealOrder.length &&
        elapsed.inMilliseconds >=
            _scrambleLeadIn.inMilliseconds +
                (_nextRevealIndex + 1) * revealThresholdMs) {
      final targetIndex = _revealOrder[_nextRevealIndex];
      if (!_revealed[targetIndex]) {
        _revealed[targetIndex] = true;
        _currentGlyphs[targetIndex] = _resolvedGlyphs[targetIndex];
        needsRebuild = true;
        _maybeHapticLight();
        
        // Trigger bounce for this letter as it reveals
        _letterBounceControllers[targetIndex].forward(from: 0);
      }
      _nextRevealIndex++;
    }

    if (elapsed >= _scrambleLeadIn && bucket != _lastGlyphBucket) {
      _lastGlyphBucket = bucket;
      for (var i = 0; i < _currentGlyphs.length; i++) {
        if (_revealed[i] || _glyphChurn[i] >= 2) {
          continue;
        }
        if (_random.nextInt(4) != 0) {
          continue;
        }
        final glyph = _glyphPool[_random.nextInt(_glyphPool.length)];
        if (_currentGlyphs[i] == glyph) {
          continue;
        }
        _currentGlyphs[i] = glyph;
        _glyphChurn[i]++;
        needsRebuild = true;
      }
    }

    if (needsRebuild) {
      setState(() {});
    }

    if (_revealed.every((element) => element)) {
      _finalizeScramble();
    }
  }

  void _finalizeScramble() {
    _scrambleTicker?.stop();
    _scrambleTicker?.dispose();
    _scrambleTicker = null;
    if (!_revealed.every((v) => v)) {
      for (var i = 0; i < _revealed.length; i++) {
        if (!_revealed[i]) {
          _revealed[i] = true;
          _currentGlyphs[i] = _resolvedGlyphs[i];
          _letterBounceControllers[i].forward(from: 0);
        }
      }
      setState(() {});
    }
    Future<void>.delayed(widget.holdDuration, _completeOnce);
  }

  void _completeInstantly() {
    for (var i = 0; i < _resolvedGlyphs.length; i++) {
      _revealed[i] = true;
      _currentGlyphs[i] = _resolvedGlyphs[i];
    }
    setState(() {});
    _completeOnce();
  }

  void _forceRevealAll() {
    bool dirty = false;
    for (var i = 0; i < _resolvedGlyphs.length; i++) {
      if (!_revealed[i] || _currentGlyphs[i] != _resolvedGlyphs[i]) {
        _revealed[i] = true;
        _currentGlyphs[i] = _resolvedGlyphs[i];
        dirty = true;
      }
    }
    if (dirty && mounted) setState(() {});
  }

  void _completeOnce() {
    if (_completed) {
      return;
    }
    _completed = true;
    _fallbackTimer?.cancel();
    _scrambleTicker?.stop(); // Ensure no more scramble updates
    _forceRevealAll();
    
    // Give a small delay to ensure the resolved text is visible/painted before exiting
    Future.delayed(const Duration(milliseconds: 100), () {
      if (!mounted) return;
      if (_exitController.isCompleted || _exitController.duration == Duration.zero) {
        if (mounted) {
          widget.onComplete?.call();
        }
        return;
      }
      _exitController.forward().whenComplete(() {
        if (mounted) {
          widget.onComplete?.call();
        }
      });
    });
  }

  void _seedGlyphs() {
    for (var i = 0; i < _currentGlyphs.length; i++) {
      _currentGlyphs[i] =
          _glyphPool[_random.nextInt(_glyphPool.length)];
    }
  }

  void _maybeHapticLight() {
    if (!widget.enableHaptics) {
      return;
    }
    unawaited(HapticFeedback.lightImpact());
  }

  void _maybeHapticMedium() {
    if (!widget.enableHaptics) {
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    final size = media?.size ?? const Size(1080, 2400);
    final baseY = size.height * 0.44;
    final dropValue = _dropCurve.value;
    final bounceValue = _bounceCurve.value;
    final bounceOffset = _bounceOffset.evaluate(_bounceController);
    final dropTranslation = (-widget.dropDistance) * (1 - dropValue);
    final morphProgress = _morphStretch.value;
    final microScale = _morphScale.value;
    final bounceScale = 1 + (1 - bounceValue) * 0.015;
    final textStyle = TextStyle(
      fontSize: 34,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
      color: widget.textColor,
    );

    final scrambleStyle = textStyle.copyWith(
      color: widget.scrambleColor,
      fontWeight: FontWeight.w500,
    );

    final textPainter = TextPainter(
      text: TextSpan(text: widget.text, style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    final pillWidth =
        ui.lerpDouble(_pillWidth, textPainter.width + 32, morphProgress) ??
            _pillWidth;
    final pillHeight =
        ui.lerpDouble(_pillHeight, _pillHeight * 0.42, morphProgress) ??
            _pillHeight;

    final shadowScale = dropValue < 1
        ? ui.lerpDouble(0.8, 1.5, dropValue) ?? 1
        : ui.lerpDouble(1.5, 1.0, bounceValue) ?? 1;
    final shadowOpacity = dropValue < 1
        ? ui.lerpDouble(0.05, 0.25, dropValue) ?? 0.25
        : ui.lerpDouble(0.25, 0.18, bounceValue) ?? 0.18;
    final normalizedShadow = (shadowScale - 0.8).clamp(0.0, 1.0);
    final shadowBlur =
        ui.lerpDouble(_shadowBaseBlur, _shadowMaxBlur, normalizedShadow) ??
            _shadowBaseBlur;
    final glowOpacity = (1 - bounceValue).clamp(0.0, 1.0) * 0.32;

    final pillOpacityBase =
        1 - Curves.easeOut.transform(morphProgress.clamp(0, 1));
    final pillOpacity = pillOpacityBase * (0.9 + 0.1 * bounceValue);
    final textOpacity = Curves.easeIn.transform(morphProgress.clamp(0, 1));
    final settled = _revealed.every((element) => element);

    // Force final text if completed
    if (_completed) {
      return Text(
        widget.text,
        style: widget.textStyle ??
            Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                  color: Theme.of(context).colorScheme.primary,
                ),
      );
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: FadeTransition(
        opacity: ReverseAnimation(_exitOpacity),
        child: Transform.translate(
          offset: Offset(0, _exitLift.value),
          child: Scaffold(
            backgroundColor: widget.backgroundColor,
            body: Stack(
              children: [
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(0, baseY + dropTranslation + bounceOffset -
                        size.height / 2),
                    child: Align(
                      alignment: Alignment.center,
                      child: Transform.scale(
                        scale: microScale * bounceScale,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _PillDrop(
                              width: pillWidth,
                              height: pillHeight,
                              color: widget.pillColor,
                              highlightColor: widget.pillHighlightColor,
                              pillOpacity: pillOpacity.clamp(0, 1),
                              shadowScale: shadowScale,
                              shadowOpacity: shadowOpacity.clamp(0, 1),
                              shadowBlur: shadowBlur,
                              glowOpacity: glowOpacity,
                            ),
                            const SizedBox(height: 32),
                            Opacity(
                              opacity: textOpacity.clamp(0, 1),
                              child: _ScrambledGlyphs(
                                glyphs: _currentGlyphs,
                                resolvedGlyphs: _resolvedGlyphs,
                                revealed: _revealed,
                                resolvedStyle: textStyle,
                                scrambleStyle: scrambleStyle,
                                settled: settled,
                                letterAnimations: _letterBounceAnimations,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillDrop extends StatelessWidget {
  const _PillDrop({
    required this.width,
    required this.height,
    required this.color,
    required this.highlightColor,
    required this.pillOpacity,
    required this.shadowScale,
    required this.shadowOpacity,
    required this.shadowBlur,
    required this.glowOpacity,
  });

  final double width;
  final double height;
  final Color color;
  final Color highlightColor;
  final double pillOpacity;
  final double shadowScale;
  final double shadowOpacity;
  final double shadowBlur;
  final double glowOpacity;

  @override
  Widget build(BuildContext context) {
    final shadowWidth = width * (1.1 + (shadowScale - 1).clamp(-0.2, 0.4));
    return SizedBox(
      width: shadowWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Opacity(
            opacity: pillOpacity,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeInOut,
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: Color.lerp(color, highlightColor, 0.18),
                borderRadius: BorderRadius.circular(height),
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: 0.92),
                    highlightColor.withValues(alpha: 0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: Container(
                  height: height * 0.34,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(height),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Opacity(
            opacity: shadowOpacity,
            child: Container(
              width: shadowWidth,
              height: height * 0.9,
              decoration: BoxDecoration(
                color:
                    Colors.black.withValues(alpha: shadowOpacity * 0.7),
                borderRadius: BorderRadius.circular(height * 0.8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black
                        .withValues(alpha: shadowOpacity * 0.9),
                    blurRadius: shadowBlur,
                    spreadRadius: shadowBlur * 0.12,
                  ),
                  BoxShadow(
                    color: highlightColor.withValues(alpha: glowOpacity),
                    blurRadius: shadowBlur * 1.6,
                    spreadRadius: shadowBlur * 0.4,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScrambledGlyphs extends StatelessWidget {
  const _ScrambledGlyphs({
    required this.glyphs,
    required this.resolvedGlyphs,
    required this.revealed,
    required this.resolvedStyle,
    required this.scrambleStyle,
    required this.settled,
    required this.letterAnimations,
  });

  final List<String> glyphs;
  final List<String> resolvedGlyphs;
  final List<bool> revealed;
  final TextStyle resolvedStyle;
  final TextStyle scrambleStyle;
  final bool settled;
  final List<Animation<double>> letterAnimations;

  @override
  Widget build(BuildContext context) {
    final label = resolvedGlyphs.join();
    return Semantics(
      readOnly: true,
      label: settled ? label : null,
      child: ExcludeSemantics(
        excluding: !settled,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < glyphs.length; i++)
              Transform.translate(
                offset: Offset(0, letterAnimations[i].value),
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 160),
                  style: (revealed[i] || settled)
                      ? resolvedStyle
                      : scrambleStyle,
                  curve: Curves.easeOut,
                  child: Text((revealed[i] || settled)
                      ? resolvedGlyphs[i]
                      : glyphs[i]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

List<int> _buildRevealOrder(int length, RevealDirection direction) {
  if (length <= 1) {
    return List<int>.generate(length, (i) => i);
  }
  switch (direction) {
    case RevealDirection.leftToRight:
      return List<int>.generate(length, (i) => i);
    case RevealDirection.rightToLeft:
      return List<int>.generate(length, (i) => length - 1 - i);
    case RevealDirection.centerOut:
      final indices = <int>[];
      var left = (length - 1) ~/ 2;
      var right = length.isEven ? left + 1 : left;
      while (indices.length < length) {
        if (left >= 0) {
          indices.add(left);
          left--;
        }
        if (indices.length == length) {
          break;
        }
        if (right < length) {
          indices.add(right);
          right++;
        }
      }
      return indices;
  }
}
