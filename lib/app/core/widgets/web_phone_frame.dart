import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// On a wide web window (desktop / laptop browser), shows the app inside an
/// iPhone 16 Pro Max style frame, centred on a dark backdrop, so the web link
/// looks like the phone app. Phones, narrow windows and native builds get the
/// app full screen, unchanged.
class WebPhoneFrame extends StatelessWidget {
  const WebPhoneFrame({super.key, required this.child});

  final Widget child;

  // iPhone 16 Pro Max screen in logical pixels, and its safe-area insets.
  static const Size screen = Size(440, 956);
  static const EdgeInsets safeArea = EdgeInsets.only(top: 59, bottom: 34);

  static const double _metal = 3; // titanium edge
  static const double _bezel = 10; // black border around the screen
  static const double _button = 4; // side buttons stick out this much
  static const double _screenRadius = 56;

  /// Show the frame only when there is clearly more room than a phone.
  static bool shouldFrame(Size window) => kIsWeb && window.width >= 700 && window.height >= 560;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    if (!shouldFrame(mq.size)) return child;

    final body = Size(screen.width + 2 * (_metal + _bezel), screen.height + 2 * (_metal + _bezel));
    final total = Size(body.width + 2 * _button, body.height);

    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.7, -0.9),
          radius: 1.4,
          colors: [Color(0xFF1C3A2E), Color(0xFF0B1611), Color(0xFF070D0A)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox.fromSize(
              size: total,
              child: Stack(
                children: [
                  // Side buttons: action + volume on the left, power on the right.
                  ..._sideButtons(body),
                  Positioned(
                    left: _button,
                    top: 0,
                    width: body.width,
                    height: body.height,
                    child: _PhoneBody(
                      radius: _screenRadius + _bezel + _metal,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(_screenRadius),
                        child: MediaQuery(
                          data: mq.copyWith(
                            size: screen,
                            padding: safeArea,
                            viewPadding: safeArea,
                            viewInsets: EdgeInsets.zero,
                          ),
                          child: Stack(
                            children: [
                              Positioned.fill(child: child),
                              const _DynamicIsland(),
                              const _HomeIndicator(),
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
      ),
    );
  }

  static List<Widget> _sideButtons(Size body) {
    Widget button({required bool left, required double top, required double height}) => Positioned(
      left: left ? 0 : null,
      right: left ? null : 0,
      top: top,
      width: _button + 2,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF4A4A4E), Color(0xFF2A2A2D)]),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
    return [
      button(left: true, top: 170, height: 34),
      button(left: true, top: 230, height: 64),
      button(left: true, top: 308, height: 64),
      button(left: false, top: 260, height: 104),
    ];
  }
}

/// Titanium edge + black bezel with a soft drop shadow.
class _PhoneBody extends StatelessWidget {
  const _PhoneBody({required this.radius, required this.child});

  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF8E8E93), Color(0xFF3A3A3C), Color(0xFF6E6E73), Color(0xFF2C2C2E)],
          stops: [0, 0.35, 0.7, 1],
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x99000000), blurRadius: 60, offset: Offset(0, 30)),
          BoxShadow(color: Color(0x40000000), blurRadius: 12, offset: Offset(0, 4)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(WebPhoneFrame._metal),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(radius - WebPhoneFrame._metal),
          ),
          child: Padding(padding: const EdgeInsets.all(WebPhoneFrame._bezel), child: child),
        ),
      ),
    );
  }
}

class _DynamicIsland extends StatelessWidget {
  const _DynamicIsland();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 11,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 126,
            height: 37,
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 8,
      left: 0,
      right: 0,
      child: IgnorePointer(
        child: Center(
          child: Container(
            width: 150,
            height: 5,
            decoration: BoxDecoration(color: const Color(0xCC111111), borderRadius: BorderRadius.circular(3)),
          ),
        ),
      ),
    );
  }
}
