import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

void main() {
  runApp(const LiquidOpticalMusicDemo());
}

class LiquidOpticalMusicDemo extends StatelessWidget {
  const LiquidOpticalMusicDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LiquidOpticalMusicScreen(),
    );
  }
}

class LiquidOpticalMusicScreen extends StatefulWidget {
  const LiquidOpticalMusicScreen({super.key});

  @override
  State<LiquidOpticalMusicScreen> createState() => _LiquidOpticalMusicScreenState();
}

class _LiquidOpticalMusicScreenState extends State<LiquidOpticalMusicScreen>
    with TickerProviderStateMixin {
  late final AnimationController _drift;
  late final AnimationController _tap;
  Offset _pointer = Offset.zero;
  Offset _dockPointer = Offset.zero;
  bool _hoveringDock = false;

  @override
  void initState() {
    super.initState();
    _drift = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
    _tap = AnimationController(vsync: this, duration: const Duration(milliseconds: 720));
  }

  @override
  void dispose() {
    _drift.dispose();
    _tap.dispose();
    super.dispose();
  }

  void _updatePointer(Offset global, Size size) {
    setState(() {
      _pointer = Offset(
        ((global.dx / size.width) * 2 - 1).clamp(-1.0, 1.0),
        ((global.dy / size.height) * 2 - 1).clamp(-1.0, 1.0),
      );
      _dockPointer = global;
    });
  }

  void _tapDock() {
    _tap.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return Listener(
            onPointerHover: (event) => _updatePointer(event.localPosition, size),
            onPointerMove: (event) => _updatePointer(event.localPosition, size),
            onPointerDown: (event) {
              _updatePointer(event.localPosition, size);
              _tapDock();
            },
            child: AnimatedBuilder(
              animation: Listenable.merge([_drift, _tap]),
              builder: (context, _) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: CustomPaint(
                        painter: _AlbumAtmospherePainter(_drift.value, _pointer),
                      ),
                    ),
                    const _StatusBarReplica(),
                    const Positioned(
                      top: 126,
                      left: 28,
                      right: 28,
                      child: _LyricStack(),
                    ),
                    const Positioned(
                      left: 30,
                      right: 30,
                      bottom: 188,
                      child: _TrackInfo(),
                    ),
                    Positioned(
                      right: 26,
                      top: size.height * .29,
                      child: _ActionRail(drift: _drift.value, pointer: _pointer),
                    ),
                    Positioned(
                      left: 22,
                      right: 22,
                      bottom: 30,
                      height: 118,
                      child: MouseRegion(
                        onEnter: (_) => setState(() => _hoveringDock = true),
                        onExit: (_) => setState(() => _hoveringDock = false),
                        child: GestureDetector(
                          onTapDown: (_) => _tapDock(),
                          child: LiquidOpticalDock(
                            drift: _drift.value,
                            tap: _tap.value,
                            pointer: _pointer,
                            dockPointer: _dockPointer,
                            hovering: _hoveringDock,
                          ),
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 8,
                      child: _HomeIndicator(),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class LiquidOpticalDock extends StatelessWidget {
  const LiquidOpticalDock({
    super.key,
    required this.drift,
    required this.tap,
    required this.pointer,
    required this.dockPointer,
    required this.hovering,
  });

  final double drift;
  final double tap;
  final Offset pointer;
  final Offset dockPointer;
  final bool hovering;

  @override
  Widget build(BuildContext context) {
    final compression = math.sin(tap * math.pi) * 7;
    return Transform.translate(
      offset: Offset(0, -8 + compression * .18),
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            top: 30 + compression,
            child: CustomPaint(
              painter: _LiquidDockPainter(
                drift: drift,
                tap: tap,
                pointer: pointer,
                hovering: hovering,
              ),
            ),
          ),
          Positioned(
            left: 58,
            bottom: 28,
            child: _DockItem(icon: Icons.search_rounded, label: 'Explore', glow: .18 + pointer.dx.abs() * .08),
          ),
          Positioned(
            right: 58,
            bottom: 28,
            child: _DockItem(icon: Icons.person_outline_rounded, label: 'Profile', glow: .16 + pointer.dy.abs() * .08),
          ),
          Positioned(
            bottom: 18 - compression * .35,
            child: _CenterOrb(drift: drift, tap: tap, pointer: pointer),
          ),
        ],
      ),
    );
  }
}

class _LiquidDockPainter extends CustomPainter {
  _LiquidDockPainter({required this.drift, required this.tap, required this.pointer, required this.hovering});

  final double drift;
  final double tap;
  final Offset pointer;
  final bool hovering;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height * .74);
    final rrect = RRect.fromRectAndRadius(rect.deflate(3), Radius.circular(rect.height * .48));
    final phase = drift * math.pi * 2;
    final pulse = math.sin(phase * 1.7) * .5 + .5;
    final press = math.sin(tap * math.pi);

    canvas.drawRRect(
      rrect.shift(const Offset(0, 16)),
      Paint()
        ..color = const Color(0xAA000613)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22),
    );

    final body = Paint()
      ..shader = ui.Gradient.linear(
        rect.topLeft,
        rect.bottomRight,
        [
          Color.lerp(const Color(0xEE26334C), const Color(0xF039435E), pulse)!,
          const Color(0xD90A1020),
          Color.lerp(const Color(0xEE161C2B), const Color(0xDD242B3D), 1 - pulse)!,
        ],
        [0, .52, 1],
      );
    canvas.drawRRect(rrect, body);

    final volume = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width * (.5 + pointer.dx * .08), rect.height * (.22 + pointer.dy * .04)),
        size.width * .58,
        [
          Color.fromRGBO(154, 185, 255, .20 + press * .10),
          const Color.fromRGBO(87, 96, 137, .10),
          const Color.fromRGBO(2, 5, 14, .48),
        ],
        [0, .48, 1],
      );
    canvas.drawRRect(rrect.deflate(7), volume);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = ui.Gradient.linear(
        Offset(pointer.dx * 70, 0),
        Offset(size.width, rect.height),
        [
          const Color.fromRGBO(190, 212, 255, .80),
          const Color.fromRGBO(255, 255, 255, .10),
          const Color.fromRGBO(125, 83, 255, .55),
          const Color.fromRGBO(255, 255, 255, .22),
        ],
      );
    canvas.drawRRect(rrect, edge);

    final innerEdge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..shader = ui.Gradient.linear(
        rect.topCenter + Offset(math.sin(phase) * 80, 0),
        rect.bottomCenter,
        [
          const Color.fromRGBO(255, 255, 255, .20),
          Colors.transparent,
          const Color.fromRGBO(152, 173, 255, .16),
        ],
      );
    canvas.drawRRect(rrect.deflate(8), innerEdge);

    final chromeY = rect.height * (.18 + .07 * math.sin(phase * 1.3));
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * (.3 + .22 * math.sin(phase * .83) + pointer.dx * .06), chromeY),
        width: size.width * .78,
        height: 28,
      ),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, chromeY - 14),
          Offset(size.width, chromeY + 14),
          [Colors.transparent, const Color.fromRGBO(255, 255, 255, .34 + press * .22), Colors.transparent],
          [.18, .5, .84],
        ),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * (.65 + .16 * math.cos(phase * .71)), rect.height * (.68 + pointer.dy * .03)),
        width: size.width * .58,
        height: 42,
      ),
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * .62, rect.height * .65),
          size.width * .34,
          [const Color.fromRGBO(120, 138, 190, .22), Colors.transparent],
        ),
    );
    canvas.drawCircle(
      Offset(size.width * (.5 + pointer.dx * .34), rect.height * (.24 + pointer.dy * .16)),
      18 + press * 16,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(size.width * (.5 + pointer.dx * .34), rect.height * (.24 + pointer.dy * .16)),
          36 + press * 30,
          [const Color.fromRGBO(255, 255, 255, .45), Colors.transparent],
        ),
    );
    canvas.restore();

    final red = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color.fromRGBO(255, 88, 96, .18);
    final blue = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = const Color.fromRGBO(82, 156, 255, .20);
    canvas.drawRRect(rrect.shift(const Offset(-1.2, .8)), red);
    canvas.drawRRect(rrect.shift(const Offset(1.4, -.9)), blue);
  }

  @override
  bool shouldRepaint(covariant _LiquidDockPainter oldDelegate) => true;
}

class _CenterOrb extends StatelessWidget {
  const _CenterOrb({required this.drift, required this.tap, required this.pointer});

  final double drift;
  final double tap;
  final Offset pointer;

  @override
  Widget build(BuildContext context) {
    final press = math.sin(tap * math.pi);
    return Transform.scale(
      scale: 1 - press * .055,
      child: CustomPaint(
        size: const Size(104, 104),
        painter: _OrbPainter(drift: drift, tap: tap, pointer: pointer),
        child: SizedBox(
          width: 104,
          height: 104,
          child: Center(
            child: CustomPaint(
              size: const Size(48, 48),
              painter: _WaveGlyphPainter(drift: drift),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.drift, required this.tap, required this.pointer});
  final double drift;
  final double tap;
  final Offset pointer;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final phase = drift * math.pi * 2;
    final press = math.sin(tap * math.pi);
    canvas.drawCircle(c + const Offset(0, 12), 46, Paint()..color = const Color(0xBB030614)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18));
    canvas.drawCircle(c, 46, Paint()..shader = ui.Gradient.radial(c + Offset(pointer.dx * 10, pointer.dy * 8), 54, [const Color(0xFF33405F), const Color(0xFF12192E), const Color(0xFF030712)], [0, .54, 1]));
    canvas.drawCircle(c, 39, Paint()..shader = ui.Gradient.radial(c + Offset(math.cos(phase) * 11, math.sin(phase * .8) * 8), 42, [Color.fromRGBO(135, 105, 255, .52 + press * .25), const Color.fromRGBO(75, 62, 180, .18), Colors.transparent]));
    canvas.drawCircle(c, 45, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.2..shader = ui.Gradient.sweep(c, [const Color.fromRGBO(255,255,255,.82), const Color.fromRGBO(132,166,255,.18), const Color.fromRGBO(91,64,255,.72), const Color.fromRGBO(255,255,255,.82)], [0, .34, .72, 1], TileMode.clamp, phase, phase + math.pi * 2));
    canvas.drawArc(Rect.fromCircle(center: c, radius: 35), phase * .9, 1.45, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 7..strokeCap = StrokeCap.round..shader = ui.Gradient.linear(c + const Offset(-30, -20), c + const Offset(32, 18), [Colors.white.withOpacity(.85 + press * .15), Colors.white.withOpacity(.05)]));
    canvas.drawCircle(c + Offset(-14 + pointer.dx * 11, -18 + pointer.dy * 8), 10 + press * 5, Paint()..shader = ui.Gradient.radial(c + const Offset(-14, -18), 20, [Colors.white.withOpacity(.62), Colors.transparent]));
    if (tap > 0) {
      canvas.drawCircle(c, 20 + tap * 52, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.4 * (1 - tap)..color = Color.fromRGBO(195, 206, 255, .55 * (1 - tap)));
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) => true;
}

class _WaveGlyphPainter extends CustomPainter {
  _WaveGlyphPainter({required this.drift});
  final double drift;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white..strokeWidth = 4..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final x = 8.0 + i * 8;
      final h = 12 + math.sin(drift * math.pi * 2 + i) * 5 + (i == 2 ? 18 : 0);
      canvas.drawLine(Offset(x, size.height / 2 - h / 2), Offset(x, size.height / 2 + h / 2), p..color = Colors.white.withOpacity(.72 + i * .05));
    }
  }
  @override
  bool shouldRepaint(covariant _WaveGlyphPainter oldDelegate) => true;
}

class _DockItem extends StatelessWidget {
  const _DockItem({required this.icon, required this.label, required this.glow});
  final IconData icon;
  final String label;
  final double glow;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white.withOpacity(.88), size: 34, shadows: [Shadow(color: Colors.white.withOpacity(glow), blurRadius: 14)]),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white.withOpacity(.9), fontSize: 16, fontWeight: FontWeight.w400)),
      ],
    );
  }
}

class _AlbumAtmospherePainter extends CustomPainter {
  _AlbumAtmospherePainter(this.drift, this.pointer);
  final double drift;
  final Offset pointer;
  @override
  void paint(Canvas canvas, Size size) {
    final phase = drift * math.pi * 2;
    final bg = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(bg, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), [const Color(0xFF061426), const Color(0xFF15243A), const Color(0xFF020611)]));
    canvas.drawCircle(Offset(size.width * (.35 + pointer.dx * .03), size.height * .48), size.width * .52, Paint()..shader = ui.Gradient.radial(Offset(size.width * .35, size.height * .46), size.width * .56, [const Color.fromRGBO(160, 185, 220, .42), Colors.transparent]));
    canvas.drawCircle(Offset(size.width * .82, size.height * (.63 + math.sin(phase) * .02)), size.width * .36, Paint()..shader = ui.Gradient.radial(Offset(size.width * .82, size.height * .62), size.width * .38, [const Color.fromRGBO(190, 112, 95, .22), Colors.transparent]));
    final head = Paint()..shader = ui.Gradient.radial(Offset(size.width * .48, size.height * .53), size.width * .32, [const Color(0xFF22202A), const Color(0xFF090B14), Colors.transparent], [0, .54, 1]);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * .48, size.height * .54), width: size.width * .45, height: size.height * .38), head);
    canvas.drawOval(Rect.fromCenter(center: Offset(size.width * .40, size.height * .51), width: size.width * .22, height: size.height * .18), Paint()..color = const Color(0xFF3A2630).withOpacity(.75));
    canvas.drawCircle(Offset(size.width * .57, size.height * .51), size.width * .09, Paint()..color = const Color(0xFF071126));
    canvas.drawCircle(Offset(size.width * .57, size.height * .51), size.width * .065, Paint()..style = PaintingStyle.stroke..strokeWidth = 5..color = const Color(0xFF1B2A46));
    canvas.drawRect(bg, Paint()..shader = ui.Gradient.radial(size.center(Offset.zero), size.height * .68, [Colors.transparent, const Color(0xDD02050D)]));
  }
  @override
  bool shouldRepaint(covariant _AlbumAtmospherePainter oldDelegate) => true;
}

class _StatusBarReplica extends StatelessWidget {
  const _StatusBarReplica();
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('9:41', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
            Row(children: const [Icon(Icons.signal_cellular_alt_rounded, color: Colors.white), SizedBox(width: 8), Icon(Icons.wifi_rounded, color: Colors.white), SizedBox(width: 8), Icon(Icons.battery_full_rounded, color: Colors.white)]),
          ],
        ),
      ),
    );
  }
}

class _LyricStack extends StatelessWidget {
  const _LyricStack();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('These lighted up dreams', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(.26), fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        const Text('I can’t ever drown my demons', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 31, fontWeight: FontWeight.w800, height: 1.18)),
        const SizedBox(height: 20),
        Text('They know how to swim', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withOpacity(.32), fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 22),
        Text('•  •  •  │  •  •  •', style: TextStyle(color: Colors.white.withOpacity(.75), fontSize: 28, letterSpacing: 4)),
      ],
    );
  }
}

class _ActionRail extends StatelessWidget {
  const _ActionRail({required this.drift, required this.pointer});
  final double drift;
  final Offset pointer;
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RailPainter(drift, pointer),
      child: SizedBox(
        width: 76,
        height: 360,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const [
            _RailButton(Icons.favorite_rounded, '23.4K'),
            _RailButton(Icons.chat_bubble_rounded, '123'),
            _RailButton(Icons.download_rounded, 'Download'),
            _RailButton(Icons.reply_rounded, 'Share'),
            _RailButton(Icons.more_horiz_rounded, 'More'),
          ],
        ),
      ),
    );
  }
}

class _RailPainter extends CustomPainter {
  _RailPainter(this.drift, this.pointer);
  final double drift;
  final Offset pointer;
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(38));
    canvas.drawRRect(r, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), [const Color.fromRGBO(255,255,255,.18), const Color.fromRGBO(20,25,39,.50), const Color.fromRGBO(255,255,255,.12)]));
    canvas.drawRRect(r.deflate(1), Paint()..style = PaintingStyle.stroke..strokeWidth = 1..color = Colors.white.withOpacity(.24));
  }
  @override
  bool shouldRepaint(covariant _RailPainter oldDelegate) => true;
}

class _RailButton extends StatelessWidget {
  const _RailButton(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Column(children: [CircleAvatar(radius: 24, backgroundColor: Colors.white.withOpacity(.11), child: Icon(icon, color: Colors.white, size: 27)), const SizedBox(height: 4), Text(label, style: const TextStyle(color: Colors.white, fontSize: 13))]);
  }
}

class _TrackInfo extends StatelessWidget {
  const _TrackInfo();
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('After Dark', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Row(children: const [Text('Mr.Kitty', style: TextStyle(color: Colors.white70, fontSize: 22)), SizedBox(width: 8), Icon(Icons.verified_rounded, color: Color(0xFF9FC7FF), size: 18)]),
      const SizedBox(height: 28),
      ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: .42, minHeight: 4, backgroundColor: Colors.white24, valueColor: const AlwaysStoppedAnimation(Colors.white))),
      const SizedBox(height: 8),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: const [Text('1:24', style: TextStyle(color: Colors.white, fontSize: 16)), Text('3:46', style: TextStyle(color: Colors.white, fontSize: 16))]),
      const SizedBox(height: 10),
      const Center(child: Text('Swipe down for next song\n⌄', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 18, height: 1.1))),
    ]);
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();
  @override
  Widget build(BuildContext context) => Center(child: Container(width: 150, height: 5, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5))));
}
