import 'dart:io';

import 'package:flutter/material.dart';

import '../../data/game_store.dart';
import '../../data/personal_plant.dart';
import '../../data/species.dart';
import '../../ui/flora_design.dart';
import '../../ui/flora_scrapbook.dart';

class PlantdexPage extends StatefulWidget {
  const PlantdexPage({
    super.key,
    required this.state,
    required this.onAddPlant,
    required this.onOpenPlant,
    this.showSampleGuide = false,
  });

  final GameSnapshot state;
  final VoidCallback onAddPlant;
  final ValueChanged<PersonalPlant> onOpenPlant;
  final bool showSampleGuide;

  @override
  State<PlantdexPage> createState() => _PlantdexPageState();
}

class _PlantdexPageState extends State<PlantdexPage> {
  late bool myPlants;
  String query = '';

  @override
  void initState() {
    super.initState();
    myPlants = !widget.showSampleGuide;
  }

  @override
  Widget build(BuildContext context) {
    final searchTerm = query.trim().toLowerCase();
    final personal = widget.state.plants.where((plant) {
      final species = speciesById(plant.speciesId);
      return '${plant.displayName} ${plant.plantLabel} ${plant.placeLabel} '
              '${species?.scientificName ?? ''} ${species?.family ?? ''}'
          .toLowerCase()
          .contains(searchTerm);
    }).toList();
    final sample = seedSpecies
        .where((species) =>
            '${species.commonName} ${species.scientificName} ${species.family}'
                .toLowerCase()
                .contains(searchTerm))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Plantdex')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
          children: [
            SizedBox(
              height: 160,
              child: Stack(children: [
                const Positioned(
                    left: 0,
                    top: 22,
                    child: Text('Your little\nfield guide.',
                        style: FloraType.display)),
                const Positioned(
                    top: -8,
                    right: 2,
                    child: FloraCutout('scrap_leaf_cutout.png',
                        width: 92, height: 137, angle: 9)),
                Positioned(
                    right: 4,
                    bottom: 5,
                    child: FloraStamp('${widget.state.plants.length} KEPT')),
              ]),
            ),
            const SizedBox(height: 10),
            Text('Your photos first. Browse the sample guide too.',
                style: FloraType.body.copyWith(color: FloraPalette.muted)),
            const SizedBox(height: 22),
            TextField(
              onChanged: (value) => setState(() => query = value),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                labelText: 'Search plants',
                hintText: 'Name, family, or place',
              ),
            ),
            const SizedBox(height: 15),
            Wrap(spacing: 9, children: [
              _filter('My plants', true),
              _filter('Sample guide', false),
            ]),
            const SizedBox(height: 19),
            if (myPlants) ...[
              if (personal.isEmpty && query.isNotEmpty)
                const _NoResults()
              else if (personal.isEmpty)
                _EmptyPlants(onAddPlant: widget.onAddPlant)
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: personal.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: .86,
                  ),
                  itemBuilder: (context, index) {
                    final plant = personal[index];
                    return _PersonalCard(
                        plant: plant,
                        taped: index.isEven,
                        onTap: () => widget.onOpenPlant(plant));
                  },
                ),
            ] else ...[
              Text(
                  'Eight illustrative entries. Names and artwork are not a verified botanical reference.',
                  style: FloraType.caption),
              const SizedBox(height: 12),
              if (sample.isEmpty)
                const _NoResults()
              else
                for (final species in sample)
                  _SampleCard(
                    species: species,
                    seen: widget.state.unlockedIds.contains(species.id),
                  ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _filter(String label, bool value) {
    final active = myPlants == value;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      onSelected: (_) => setState(() => myPlants = value),
      selectedColor: FloraPalette.lime,
      backgroundColor: FloraPalette.surface,
      side: BorderSide(color: active ? FloraPalette.lime : FloraPalette.line),
      labelStyle: TextStyle(
          color: FloraPalette.ink,
          fontWeight: active ? FontWeight.w800 : FontWeight.w600),
    );
  }
}

class _PersonalCard extends StatelessWidget {
  const _PersonalCard(
      {required this.plant, required this.taped, required this.onTap});
  final PersonalPlant plant;
  final bool taped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: FloraPaperPhoto(
              tape: taped,
              angle: taped ? -1 : 1,
              caption: plant.displayName,
              child: AspectRatio(
                aspectRatio: 1.05,
                child: plant.latestVisit == null
                    ? const ColoredBox(
                        color: FloraPalette.mint,
                        child: Icon(Icons.spa_outlined, size: 48))
                    : Image.file(
                        File(plant.latestVisit!.imagePath),
                        fit: BoxFit.cover,
                        cacheWidth: 500,
                        errorBuilder: (_, __, ___) => const ColoredBox(
                            color: FloraPalette.mint,
                            child: Icon(Icons.broken_image_outlined)),
                      ),
              ),
            ),
          ),
        ),
      );
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({required this.species, required this.seen});
  final Species species;
  final bool seen;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Material(
          color: FloraPalette.surface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => showModalBottomSheet<void>(
              context: context,
              showDragHandle: true,
              backgroundColor: FloraPalette.background,
              builder: (context) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FloraStamp(seen ? 'SEEN BY YOU' : 'SAMPLE ENTRY'),
                      const SizedBox(height: 17),
                      Text(species.commonName, style: FloraType.display),
                      Text(species.scientificName,
                          style: FloraType.body
                              .copyWith(color: FloraPalette.muted)),
                      const SizedBox(height: 17),
                      Text(species.description, style: FloraType.body),
                      const SizedBox(height: 12),
                      Text('Family: ${species.family}',
                          style: FloraType.caption),
                      const SizedBox(height: 18),
                      const Text(
                          'This sample guide is illustrative. A name selected in FLORA is not an expert identification.',
                          style: FloraType.caption),
                    ],
                  ),
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(children: [
                Container(
                  width: 76,
                  height: 76,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: Color(species.color),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text(species.glyph,
                      style: const TextStyle(
                          fontSize: 41, color: FloraPalette.ink)),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(species.commonName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: FloraType.body
                              .copyWith(fontWeight: FontWeight.w800)),
                      Text(species.scientificName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FloraType.caption),
                      if (seen)
                        Text('Seen by you',
                            style: FloraType.caption
                                .copyWith(color: FloraPalette.signal)),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_outward_rounded,
                    color: FloraPalette.signal),
              ]),
            ),
          ),
        ),
      );
}

class _EmptyPlants extends StatelessWidget {
  const _EmptyPlants({required this.onAddPlant});
  final VoidCallback onAddPlant;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
        decoration: BoxDecoration(
            color: FloraPalette.lilac, borderRadius: BorderRadius.circular(20)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Center(
              child: FloraCutout('scrap_sunflower_cutout.png',
                  width: 170, height: 210, angle: 7)),
          Text('Your first plant goes here.', style: FloraType.title),
          const SizedBox(height: 7),
          Text('Take a photo in FLORA to start your Plantdex.',
              style: FloraType.body.copyWith(color: FloraPalette.muted)),
          const SizedBox(height: 16),
          FilledButton.icon(
              onPressed: onAddPlant,
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Add a plant'),
              style: FilledButton.styleFrom(
                  backgroundColor: FloraPalette.lime,
                  foregroundColor: FloraPalette.ink)),
        ]),
      );
}

class _NoResults extends StatelessWidget {
  const _NoResults();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Center(
            child:
                Text('No matches. Try another search.', style: FloraType.body)),
      );
}
