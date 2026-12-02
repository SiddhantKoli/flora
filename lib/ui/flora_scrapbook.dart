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

/// An isolated paper botanical from the supplied collage references.
/// Decorative only: these are not illustrations of catalog species.
class FloraCutout extends StatelessWidget {
  const FloraCutout(this.asset,
      {super.key, this.width = 120, this.height, this.angle = 0});

  final String asset;
  final double width;
  final double? height;
  final double angle;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Transform.rotate(
          angle: angle * math.pi / 180,
          child: Image.asset('assets/images/$asset',
              width: width,
              height: height,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium),
        ),
      );
}

/// A loose note with uneven paper edges, rather than a rounded app card.
class FloraPaperSlip extends StatelessWidget {
  const FloraPaperSlip(
      {super.key,
      required this.child,
      this.color = FloraPalette.surface,
      this.angle = 0});

  final Widget child;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: angle * math.pi / 180,
        child: DecoratedBox(
          decoration: BoxDecoration(boxShadow: [
            BoxShadow(
              color: FloraPalette.ink.withValues(alpha: .16),
              blurRadius: 11,
              offset: const Offset(2, 6),
            ),
          ]),
          child: ClipPath(
            clipper: const _TornPaperEdge(),
            child: ColoredBox(
              color: color,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(19, 18, 19, 20),
                child: child,
              ),
            ),
          ),
        ),
      );
}

class _TornPaperEdge extends CustomClipper<Path> {
  const _TornPaperEdge();

  @override
  Path getClip(Size size) {
    final path = Path()..moveTo(0, 6);
    for (double x = 0; x <= size.width; x += 16) {
      path.lineTo(x, (x ~/ 16).isEven ? 2 : 6);
    }
    path.lineTo(size.width, 4);
    for (double y = 16; y <= size.height; y += 16) {
      path.lineTo(size.width - ((y ~/ 16).isEven ? 2 : 6), y);
    }
    path.lineTo(size.width - 4, size.height);
    for (double x = size.width - 16; x >= 0; x -= 16) {
      path.lineTo(x, size.height - ((x ~/ 16).isEven ? 2 : 6));
    }
    path.lineTo(0, size.height - 4);
    for (double y = size.height - 16; y >= 0; y -= 16) {
      path.lineTo((y ~/ 16).isEven ? 2 : 6, y);
    }
    return path..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
