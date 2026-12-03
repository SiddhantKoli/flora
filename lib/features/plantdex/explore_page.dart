import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/game_store.dart';
import '../../data/personal_plant.dart';
import '../../data/species.dart';
import '../../ui/flora_design.dart';
import '../../ui/flora_scrapbook.dart';
import 'plantdex_page.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage(
      {super.key,
      required this.state,
      required this.onAddPlant,
      required this.onOpenPlant});
  final GameSnapshot state;
  final VoidCallback onAddPlant;
  final ValueChanged<PersonalPlant> onOpenPlant;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  void openPlantdex({bool sampleGuide = false}) => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PlantdexPage(
            state: widget.state,
            showSampleGuide: sampleGuide,
            onAddPlant: () {
              Navigator.of(context).pop();
              widget.onAddPlant();
            },
            onOpenPlant: widget.onOpenPlant,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final matches = seedSpecies.toList()
      ..sort((a, b) {
        final aSeen = widget.state.unlockedIds.contains(a.id);
        final bSeen = widget.state.unlockedIds.contains(b.id);
        return aSeen == bSeen ? 0 : (aSeen ? -1 : 1);
      });
    return CustomScrollView(slivers: [
      SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
          sliver: SliverList(
              delegate: SliverChildListDelegate([
            Row(children: [
              const Text('FLORA',
                  style: TextStyle(
                      fontFamily: 'SpaceGrotesk',
                      fontWeight: FontWeight.w700,
                      fontSize: 25,
                      letterSpacing: -1.1)),
              const SizedBox(width: 6),
              const Icon(Icons.auto_awesome,
                  size: 17, color: FloraPalette.signal),
              const Spacer(),
              FloraStamp('${widget.state.plants.length} FINDS'),
            ]),
            const SizedBox(height: 16),
            _HeroStory(
                onAddPlant: widget.onAddPlant, reduceMotion: reduceMotion),
            const SizedBox(height: 28),
            Row(children: [
              Expanded(child: Text('Your plants', style: FloraType.title)),
              TextButton(onPressed: openPlantdex, child: const Text('See all')),
            ]),
            const SizedBox(height: 10),
            if (widget.state.plants.isEmpty)
              Card(
                  child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Your first plant goes here.',
                          style: FloraType.title),
                      const SizedBox(height: 8),
                      Text('Take a photo to start your own Plantdex.',
                          style: FloraType.body
                              .copyWith(color: FloraPalette.muted)),
                      const SizedBox(height: 14),
                      FilledButton(
                          onPressed: widget.onAddPlant,
                          child: const Text('Add a plant')),
                    ]),
              ))
            else
              SizedBox(
                  height: 185,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: widget.state.plants.length.clamp(0, 8),
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final plant = widget.state.plants[index];
                      return SizedBox(
                          width: 142,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () => widget.onOpenPlant(plant),
                              child: Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: FloraPaperPhoto(
                                  tape: index.isEven,
                                  angle: index.isEven ? -2 : 2,
                                  caption: plant.displayName,
                                  child: SizedBox(
                                    height: 128,
                                    width: double.infinity,
                                    child: plant.latestVisit == null
                                        ? const ColoredBox(
                                            color: FloraPalette.mint,
                                            child: Icon(Icons.spa_outlined))
                                        : Image.file(
                                            File(plant.latestVisit!.imagePath),
                                            fit: BoxFit.cover,
                                            cacheWidth: 380,
                                            errorBuilder: (_, __, ___) =>
                                                const ColoredBox(
                                                    color: FloraPalette.mint,
                                                    child: Icon(Icons
                                                        .broken_image_outlined)),
                                          ),
                                  ),
                                ),
                              ),
                            ),
                          ));
                    },
                  )),
            const SizedBox(height: 34),
            Row(children: [
              Expanded(child: Text('Sample guide', style: FloraType.title)),
              TextButton(
                  onPressed: () => openPlantdex(sampleGuide: true),
                  child: const Text('Open guide')),
            ]),
            const SizedBox(height: 6),
            Text(
                'Your finds live above. These eight sample entries are an illustrative field guide.',
                style: FloraType.body
                    .copyWith(color: FloraPalette.muted, fontSize: 13)),
            const SizedBox(height: 16),
            ...matches.take(2).map((species) {
              final seen = widget.state.unlockedIds.contains(species.id);
              return _SpeciesRow(
                  species: species,
                  seen: seen,
                  onTap: () => showModalBottomSheet<void>(
                      context: context,
                      showDragHandle: true,
                      backgroundColor: FloraPalette.background,
                      builder: (_) =>
                          _SpeciesSheet(species: species, seen: seen)));
            }),
            const SizedBox(height: 6),
            OutlinedButton.icon(
                onPressed: () => openPlantdex(sampleGuide: true),
                icon: const Icon(Icons.menu_book_outlined),
                label: const Text('Browse sample guide')),
          ]))),
    ]);
  }
}

class _HeroStory extends StatelessWidget {
  const _HeroStory({required this.onAddPlant, required this.reduceMotion});
  final VoidCallback onAddPlant;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    Widget hero = LayoutBuilder(builder: (context, constraints) {
      final textScale = MediaQuery.textScalerOf(context).scale(1);
      return SizedBox(
        height: 258 + (textScale - 1).clamp(0.0, 1.0).toDouble() * 95,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            top: 15,
            right: 13,
            bottom: 11,
            child: FloraPaperSlip(
              angle: -1,
              color: FloraPalette.surface,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FloraStamp('FIELD NOTES'),
                    const SizedBox(height: 15),
                    SizedBox(
                      width: constraints.maxWidth * .62,
                      child: Text('Keep what\nyou notice.',
                          style: FloraType.display.copyWith(fontSize: 29)),
                    ),
                    const Spacer(),
                    Text('Every find starts with a photo.',
                        style: FloraType.body.copyWith(fontSize: 13)),
                    const SizedBox(height: 8),
                    FilledButton.icon(
                      onPressed: onAddPlant,
                      style: FilledButton.styleFrom(
                          backgroundColor: FloraPalette.lime,
                          foregroundColor: FloraPalette.ink),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: const Text('Add a plant'),
                    ),
                  ]),
            ),
          ),
          const Positioned(
            top: -13,
            right: -14,
            child: FloraCutout('scrap_sunflower_cutout.png',
                width: 116, height: 165, angle: 11),
          ),
          const Positioned(
            right: 1,
            bottom: -5,
            child: FloraStamp('TAKE A LOOK', color: FloraPalette.peach),
          ),
        ]),
      );
    });
    if (!reduceMotion) hero = hero.animate().fadeIn(duration: 330.ms);
    return hero;
  }
}

class _SpeciesRow extends StatelessWidget {
  const _SpeciesRow(
      {required this.species, required this.seen, required this.onTap});
  final Species species;
  final bool seen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
          color: FloraPalette.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    Container(
                        width: 64,
                        height: 68,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: Color(species.color),
                            borderRadius: BorderRadius.circular(10)),
                        child: Text(species.glyph,
                            style: const TextStyle(
                                fontFamily: 'SpaceGrotesk',
                                fontSize: 35,
                                fontWeight: FontWeight.w700,
                                color: FloraPalette.ink))),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(species.commonName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: FloraType.body.copyWith(
                                  fontWeight: FontWeight.w800, fontSize: 16)),
                          const SizedBox(height: 3),
                          Text(seen ? 'Seen by you' : species.scientificName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FloraType.caption),
                        ])),
                    if (seen)
                      const Icon(Icons.check_circle_rounded,
                          color: FloraPalette.signal, size: 20),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_outward_rounded,
                        size: 21, color: FloraPalette.ink),
                  ])))));
}

class _SpeciesSheet extends StatelessWidget {
  const _SpeciesSheet({required this.species, required this.seen});
  final Species species;
  final bool seen;

  @override
  Widget build(BuildContext context) => SafeArea(
      child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(seen ? 'In your Plantdex' : 'Sample catalog entry',
                    style:
                        FloraType.caption.copyWith(color: FloraPalette.signal)),
                const SizedBox(height: 12),
                Text(species.commonName, style: FloraType.display),
                const SizedBox(height: 5),
                Text(species.scientificName,
                    style: FloraType.body.copyWith(color: FloraPalette.muted)),
                const SizedBox(height: 22),
                const Divider(color: FloraPalette.line),
                const SizedBox(height: 18),
                Text(species.description, style: FloraType.body),
                const SizedBox(height: 20),
                Text('Family: ${species.family}', style: FloraType.caption),
                const SizedBox(height: 20),
                Text(
                    'This catalog is illustrative. Your selection is not an expert identification.',
                    style: FloraType.caption),
              ])));
}
