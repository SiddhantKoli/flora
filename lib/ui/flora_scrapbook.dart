import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'flora_design.dart';

/// Decorative paper treatment for personal photos. The photo remains intact.
class FloraPaperPhoto extends StatelessWidget {
  const FloraPaperPhoto({
    super.key,
    required this.child,
    this.caption,
    this.angle = 0,
    this.tape = false,
  });

  final Widget child;
  final String? caption;
  final double angle;
  final bool tape;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * math.pi / 180,
      child: Stack(clipBehavior: Clip.none, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(7, 7, 7, 8),
          decoration: BoxDecoration(
            color: FloraPalette.surface,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: FloraPalette.ink.withValues(alpha: .13),
                offset: const Offset(2, 5),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: child,
            ),
            if (caption != null) ...[
              const SizedBox(height: 7),
              Text(caption!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FloraType.caption.copyWith(
                    fontFamily: 'SpaceGrotesk',
                    color: FloraPalette.ink,
                  )),
            ],
          ]),
        ),
        if (tape)
          const Positioned(
            top: -9,
            left: 0,
            right: 0,
            child: Center(child: FloraWashiTape()),
          ),
      ]),
    );
  }
}

class FloraWashiTape extends StatelessWidget {
  const FloraWashiTape({super.key});

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -.11,
        child: Container(
          width: 72,
          height: 20,
          decoration: BoxDecoration(
            color: FloraPalette.signal.withValues(alpha: .28),
            border: Border.symmetric(
              horizontal:
                  BorderSide(color: FloraPalette.signal.withValues(alpha: .13)),
            ),
          ),
        ),
      );
}

class FloraPressedFlower extends StatelessWidget {
  const FloraPressedFlower({super.key, this.size = 180, this.angle = 0});
  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Transform.rotate(
          angle: angle * math.pi / 180,
          child: Image.asset(
            'assets/images/pressed_violet_scrap.png',
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
        ),
      );
}

class FloraStamp extends StatelessWidget {
  const FloraStamp(this.label, {super.key, this.color = FloraPalette.lime});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -.055,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: FloraPalette.ink, width: 1.5),
            borderRadius: BorderRadius.circular(9),
            boxShadow: const [
              BoxShadow(color: FloraPalette.ink, offset: Offset(2, 3))
            ],
          ),
          child: Text(label,
              style: FloraType.caption.copyWith(
                  color: FloraPalette.ink, fontWeight: FontWeight.w900)),
        ),
      );
}
