import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class FloraPalette {
  static const background = Color(0xFFF5F0E6);
  static const surface = Color(0xFFFFFCF5);
  static const ink = Color(0xFF29251F);
  static const night = Color(0xFF292238);
  static const signal = Color(0xFF6846BD);
  static const coral = Color(0xFFC34D66);
  static const mint = Color(0xFFE2EBD8);
  static const muted = Color(0xFF655F59);
  static const line = Color(0xFFDDD2C0);
  static const forest = night;
  static const lime = Color(0xFFD8F872);
  static const blue = Color(0xFFE2E8ED);
  static const lilac = Color(0xFFECE3ED);
  static const peach = Color(0xFFF2D4C7);
}

class FloraType {
  static const display = TextStyle(
      fontFamily: 'SpaceGrotesk',
      fontWeight: FontWeight.w700,
      fontSize: 42,
      height: 1.02,
      letterSpacing: -2.1,
      color: FloraPalette.ink);
  static const title = TextStyle(
      fontFamily: 'SpaceGrotesk',
      fontWeight: FontWeight.w700,
      fontSize: 27,
      height: 1.08,
      letterSpacing: -1.1,
      color: FloraPalette.ink);
  static const body = TextStyle(
      fontFamily: 'DMSans',
      fontWeight: FontWeight.w500,
      fontSize: 15,
      height: 1.42,
      color: FloraPalette.ink);
  static const caption = TextStyle(
      fontFamily: 'DMSans',
      fontWeight: FontWeight.w600,
      fontSize: 12,
      height: 1.3,
      color: FloraPalette.muted);
}

class FloraNavBar extends StatelessWidget {
  const FloraNavBar(
      {super.key,
      required this.selected,
      required this.onSelect,
      required this.onScan});

  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    Widget camera = InkWell(
        onTap: onScan,
        borderRadius: BorderRadius.circular(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 51,
            height: 51,
            decoration: BoxDecoration(
              color: FloraPalette.lime,
              shape: BoxShape.circle,
              border: Border.all(color: FloraPalette.ink, width: 2),
              boxShadow: const [
                BoxShadow(color: FloraPalette.ink, offset: Offset(3, 3))
              ],
            ),
            child: const Icon(Icons.photo_camera_outlined,
                color: FloraPalette.ink, size: 27),
          ),
          const SizedBox(height: 4),
          const Text('Add',
              style: TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: FloraPalette.ink)),
        ]));
    if (!reduceMotion) {
      camera = camera.animate().fadeIn(duration: 250.ms).scale(
          begin: const Offset(.84, .84),
          duration: 360.ms,
          curve: Curves.easeOutBack);
    }
    return DecoratedBox(
        decoration: const BoxDecoration(
            color: FloraPalette.surface,
            border: Border(top: BorderSide(color: FloraPalette.line))),
        child: SafeArea(
            top: false,
            child: SizedBox(
                height: 74,
                child: Row(children: [
                  _item(0, Icons.home_outlined, 'Explore'),
                  _item(1, Icons.auto_stories_outlined, 'Journal'),
                  Expanded(
                      child: Center(
                          child: Semantics(
                              button: true,
                              label: 'Add a plant',
                              child: camera))),
                  _item(2, Icons.auto_awesome_outlined, 'Quests'),
                  _item(3, Icons.person_outline_rounded, 'You'),
                ]))));
  }

  Widget _item(int index, IconData icon, String label) {
    final active = selected == index;
    return Expanded(
        child: Semantics(
            button: true,
            selected: active,
            label: label,
            child: Material(
                color: Colors.transparent,
                child: InkWell(
                    onTap: () => onSelect(index),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              width: active ? 26 : 0,
                              height: 3,
                              decoration: BoxDecoration(
                                  color: FloraPalette.signal,
                                  borderRadius: BorderRadius.circular(3))),
                          const SizedBox(height: 7),
                          Icon(icon,
                              size: 24,
                              color: active
                                  ? FloraPalette.ink
                                  : FloraPalette.muted),
                          const SizedBox(height: 3),
                          Text(label,
                              style: TextStyle(
                                  fontFamily: 'DMSans',
                                  fontSize: 11,
                                  fontWeight: active
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: active
                                      ? FloraPalette.ink
                                      : FloraPalette.muted)),
                        ])))));
  }
}
