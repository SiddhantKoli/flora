import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../ui/flora_design.dart';
import 'camera_look.dart';

class FieldCameraShell extends StatelessWidget {
  const FieldCameraShell({
    super.key,
    required this.preview,
    required this.ready,
    required this.busy,
    required this.lookName,
    required this.selectedLookId,
    required this.onSelectLook,
    required this.flash,
    required this.onCapture,
    required this.onFlip,
    required this.onBack,
    required this.onSettings,
  });

  final Widget preview;
  final bool ready;
  final bool busy;
  final String lookName;
  final String selectedLookId;
  final ValueChanged<CameraLook> onSelectLook;
  final bool flash;
  final VoidCallback onCapture;
  final VoidCallback onFlip;
  final VoidCallback onBack;
  final VoidCallback onSettings;

  static const cameraBg = Color(0xFF170F27);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: cameraBg,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: cameraBg,
        body: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            final width = math.min(constraints.maxWidth, 530.0);
            return SingleChildScrollView(
              child: Center(
                child: SizedBox(
                  width: width,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(13, 5, 13, 22),
                    child: Column(children: [
                      Row(children: [
                        IconButton(
                          onPressed: onBack,
                          tooltip: 'Back',
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: Colors.white),
                        ),
                        const Spacer(),
                        const Icon(Icons.spa_rounded,
                            color: FloraPalette.lime, size: 25),
                        const SizedBox(width: 5),
                        const Text('FLORA',
                            style: TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontWeight: FontWeight.w800,
                                fontStyle: FontStyle.italic,
                                letterSpacing: -1,
                                color: Colors.white,
                                fontSize: 25)),
                        const Spacer(),
                        IconButton(
                          onPressed: onSettings,
                          tooltip: 'Photo looks',
                          icon: const Icon(Icons.tune_rounded,
                              color: Colors.white),
                        ),
                      ]),
                      const SizedBox(height: 7),
                      _housing(context, reduceMotion),
                      const SizedBox(height: 16),
                      Row(children: [
                        Text('LOOK  /  $lookName',
                            style: FloraType.caption
                                .copyWith(color: const Color(0xFFE6D8F5))),
                        const Spacer(),
                        const Text('EFFECTS AFTER CAPTURE',
                            style: TextStyle(
                                color: Color(0xFFB5A2C7),
                                fontSize: 9,
                                fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 9),
                      SizedBox(
                        height: 43,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kCameraLooks.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final look = kCameraLooks[index];
                            final active = look.id == selectedLookId;
                            return ChoiceChip(
                              label: Text(look.name),
                              selected: active,
                              onSelected: (_) => onSelectLook(look),
                              backgroundColor: const Color(0xFF312242),
                              selectedColor: FloraPalette.lime,
                              labelStyle: TextStyle(
                                color: active ? FloraPalette.ink : Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                              side: BorderSide(
                                  color: active
                                      ? FloraPalette.lime
                                      : const Color(0xFF6E537E)),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Take a photo. Choose the plant name next.',
                          style: FloraType.caption
                              .copyWith(color: const Color(0xFFE3D4EA))),
                    ]),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _housing(BuildContext context, bool reduceMotion) {
    Widget shutter = Semantics(
      button: true,
      enabled: ready,
      label: busy ? 'Saving photo' : 'Take plant photo',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: ready ? onCapture : null,
          customBorder: const CircleBorder(),
          child: Container(
            width: 91,
            height: 91,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: ready
                  ? const RadialGradient(colors: [
                      Color(0xFFF0FF9D),
                      FloraPalette.lime,
                      Color(0xFFB5E241),
                    ])
                  : const RadialGradient(colors: [
                      Color(0xFF9E92A8),
                      Color(0xFF71647D),
                    ]),
              border: Border.all(color: const Color(0xFFE5BDFF), width: 5),
              boxShadow: [
                const BoxShadow(
                    color: Color(0xFFA853FF), blurRadius: 20, spreadRadius: 3),
                BoxShadow(
                    color: Colors.white.withValues(alpha: .65),
                    blurRadius: 6,
                    spreadRadius: -2,
                    offset: const Offset(-2, -3)),
              ],
            ),
            child: Center(
              child: busy
                  ? const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                          strokeWidth: 3, color: FloraPalette.ink))
                  : const Icon(Icons.spa_rounded,
                      color: FloraPalette.ink, size: 35),
            ),
          ),
        ),
      ),
    );
    if (!reduceMotion) {
      shutter = shutter.animate().fadeIn(duration: 260.ms).scale(
          begin: const Offset(.88, .88),
          duration: 360.ms,
          curve: Curves.easeOutBack);
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(44),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFBB78E8),
            Color(0xFF543575),
            Color(0xFF8F45C6),
            Color(0xFF32204D),
          ],
        ),
        border: Border.all(color: const Color(0xFFDDA4FB), width: 2.5),
        boxShadow: const [
          BoxShadow(color: Color(0xFFA752F5), blurRadius: 21, spreadRadius: 1),
          BoxShadow(
              color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 12)),
        ],
      ),
      child: Stack(children: [
        Positioned.fill(
            child: ClipRRect(
                borderRadius: BorderRadius.circular(40),
                child: const CustomPaint(painter: _CircuitPainter()))),
        const Positioned(top: 21, left: 17, child: _Screw()),
        const Positioned(top: 21, right: 17, child: _Screw()),
        const Positioned(bottom: 21, left: 17, child: _Screw()),
        const Positioned(bottom: 21, right: 17, child: _Screw()),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 28, 14, 25),
          child: Column(children: [
            Row(children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                decoration: BoxDecoration(
                  color: const Color(0xFFDDB3F4),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFF1D6FF), width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0xFF6B348E), offset: Offset(2, 3))
                  ],
                ),
                child: const Text('FLORA CAM',
                    style: TextStyle(
                        color: Color(0xFF241431),
                        fontFamily: 'SpaceGrotesk',
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1)),
              ),
              const Spacer(),
              const Icon(Icons.circle, color: Color(0xFFFF5278), size: 10),
              const SizedBox(width: 5),
              const Text('LIVE',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w900)),
              const SizedBox(width: 4),
            ]),
            const SizedBox(height: 13),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF241333),
                borderRadius: BorderRadius.circular(23),
                border: Border.all(color: const Color(0xFFEDA9FF), width: 2.5),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0xFFFF89FF),
                      blurRadius: 10,
                      spreadRadius: 1),
                  BoxShadow(
                      color: Color(0xFF140B1B),
                      blurRadius: 10,
                      spreadRadius: -3)
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Stack(fit: StackFit.expand, children: [
                    preview,
                    IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: flash ? .55 : 0,
                        duration: reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 110),
                        child: const ColoredBox(color: Colors.white),
                      ),
                    ),
                    const IgnorePointer(
                        child: CustomPaint(painter: _ViewfinderPainter())),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _HardwareButton(
                icon: Icons.tune_rounded,
                label: 'All photo looks',
                onTap: onSettings,
              ),
              shutter,
              _HardwareButton(
                icon: Icons.cameraswitch_outlined,
                label: 'Flip camera',
                onTap: onFlip,
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _HardwareButton extends StatelessWidget {
  const _HardwareButton(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
        onPressed: onTap,
        tooltip: label,
        style: IconButton.styleFrom(
          backgroundColor: const Color(0xFF372349),
          side: const BorderSide(color: Color(0xFFE3AFF9), width: 2),
          minimumSize: const Size(57, 57),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
        ),
        icon: Icon(icon, size: 26, color: Colors.white),
      );
}

class _Screw extends StatelessWidget {
  const _Screw();
  @override
  Widget build(BuildContext context) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFB190B9),
          border: Border.all(color: const Color(0xFFF3D2FF), width: 2),
          boxShadow: const [
            BoxShadow(color: Color(0xFF341C4A), offset: Offset(1, 2))
          ],
        ),
        child: const Center(
            child: Text('+',
                style: TextStyle(
                    fontSize: 12, height: 1, color: Color(0xFF3E2455)))),
      );
}

class _CircuitPainter extends CustomPainter {
  const _CircuitPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final trace = Paint()
      ..color = const Color(0x66E7AFFB)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    final point = Paint()..color = const Color(0x88FFCBFF);
    for (var i = 0; i < 13; i++) {
      final x = 15.0 + i * (size.width - 30) / 12;
      final y = size.height - 82.0 - (i % 4) * 13;
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x, y)
        ..lineTo(x + (i.isEven ? 13 : -13), y - 11);
      canvas.drawPath(path, trace);
      canvas.drawCircle(Offset(x + (i.isEven ? 13 : -13), y - 11), 2, point);
    }
    for (var i = 0; i < 9; i++) {
      final x = 35.0 + i * (size.width - 70) / 8;
      canvas.drawCircle(Offset(x, 12), 1.5, point);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ViewfinderPainter extends CustomPainter {
  const _ViewfinderPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final faint = Paint()
      ..color = Colors.white.withValues(alpha: .24)
      ..strokeWidth = .7;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), faint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), faint);
    }
    final guide = Paint()
      ..color = FloraPalette.lime
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    const margin = 17.0;
    const length = 24.0;
    for (final left in [true, false]) {
      for (final top in [true, false]) {
        final x = left ? margin : size.width - margin;
        final y = top ? margin : size.height - margin;
        canvas.drawLine(
            Offset(x, y), Offset(x + (left ? length : -length), y), guide);
        canvas.drawLine(
            Offset(x, y), Offset(x, y + (top ? length : -length)), guide);
      }
    }
    final cross = Paint()
      ..color = Colors.white.withValues(alpha: .85)
      ..strokeWidth = 1.6;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawLine(center.translate(-9, 0), center.translate(9, 0), cross);
    canvas.drawLine(center.translate(0, -9), center.translate(0, 9), cross);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
