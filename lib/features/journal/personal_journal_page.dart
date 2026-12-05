import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../data/game_store.dart';
import '../../data/observation.dart';
import '../../data/personal_plant.dart';
import '../../data/species.dart';
import '../../ui/flora_design.dart';
import '../../ui/flora_scrapbook.dart';
import 'journal_calendar_page.dart';
import '../location/plant_pin_service.dart';

class PersonalJournalPage extends StatefulWidget {
  const PersonalJournalPage(
      {super.key,
      required this.state,
      required this.onChanged,
      required this.onAddPlant,
      required this.onAddVisit,
      required this.onOpenVisit});
  final GameSnapshot state;
  final Future<void> Function() onChanged;
  final Future<void> Function() onAddPlant;
  final Future<void> Function(PersonalPlant) onAddVisit;
  final Future<dynamic> Function(Observation) onOpenVisit;

  @override
  State<PersonalJournalPage> createState() => _PersonalJournalPageState();
}

class _PersonalJournalPageState extends State<PersonalJournalPage> {
  final searchController = TextEditingController();
  String search = '';
  bool unknownOnly = false;
  bool notesOnly = false;
  bool multiPhotoOnly = false;
  bool thisWeekOnly = false;
  bool oldestFirst = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void clearFilters() {
    searchController.clear();
    setState(() {
      search = '';
      unknownOnly = false;
      notesOnly = false;
      multiPhotoOnly = false;
      thisWeekOnly = false;
    });
  }

  Future<void> openPlant(PersonalPlant plant) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PersonalPlantPage(
            plantId: plant.id,
            onChanged: widget.onChanged,
            onAddVisit: widget.onAddVisit,
            onOpenVisit: widget.onOpenVisit)));
    await widget.onChanged();
  }

  Future<void> openVisit(Observation visit) async {
    await widget.onOpenVisit(visit);
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final query = search.trim().toLowerCase();
    final today = DateTime.now();
    final weekStart = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: today.weekday - 1));
    final visits = widget.state.observations.where((visit) {
      final plant = widget.state.plantById(visit.plantId);
      if (plant == null) return false;
      if (unknownOnly &&
          (plant.speciesId != null || plant.customName.trim().isNotEmpty)) {
        return false;
      }
      if (notesOnly && visit.notes.trim().isEmpty) return false;
      if (multiPhotoOnly && visit.allImagePaths.length < 2) return false;
      final date = visit.createdAt.toLocal();
      if (thisWeekOnly &&
          (date.isBefore(weekStart) ||
              !date.isBefore(weekStart.add(const Duration(days: 7))))) {
        return false;
      }
      final dateSearch =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      return '${plant.displayName} ${plant.plantLabel} ${plant.placeLabel} ${visit.notes} $dateSearch'
          .toLowerCase()
          .contains(query);
    }).toList()
      ..sort((a, b) => oldestFirst
          ? a.createdAt.compareTo(b.createdAt)
          : b.createdAt.compareTo(a.createdAt));
    Widget? featured;
    if (visits.isNotEmpty) {
      final visit = visits.first;
      final plant = widget.state.plantById(visit.plantId)!;
      featured = _FeaturedVisitCard(
          visit: visit,
          plant: plant,
          onOpenVisit: () => openVisit(visit),
          onOpenPlant: () => openPlant(plant));
      if (!reduceMotion) {
        featured = featured.animate().fadeIn(duration: 280.ms).slideY(
            begin: .04, end: 0, duration: 280.ms, curve: Curves.easeOut);
      }
    }
    return CustomScrollView(slivers: [
      SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          sliver: SliverList(
              delegate: SliverChildListDelegate([
            Row(children: [
              Expanded(
                  child: Text('Your field\njournal.',
                      style: FloraType.display.copyWith(fontSize: 38))),
              const FloraCutout('scrap_burgundy_cutout.png',
                  width: 103, height: 113, angle: 8),
            ]),
            const SizedBox(height: 10),
            Text('Every visit, photo and note in date order.',
                style: FloraType.body.copyWith(color: FloraPalette.muted)),
            const SizedBox(height: 24),
            Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${widget.state.observations.length} visits',
                      style: FloraType.title.copyWith(fontSize: 20)),
                  const Icon(Icons.auto_awesome,
                      size: 13, color: FloraPalette.signal),
                  Text('${widget.state.plants.length} plants kept',
                      style:
                          FloraType.body.copyWith(color: FloraPalette.muted)),
                ]),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => JournalCalendarPage(
                  state: widget.state,
                  onOpenVisit: widget.onOpenVisit,
                ),
              )),
              icon: const Icon(Icons.calendar_month_outlined),
              label: const Text('View visit calendar'),
            ),
            const SizedBox(height: 18),
            if (widget.state.observations.isEmpty)
              _EmptyJournal(onAddPlant: widget.onAddPlant)
            else ...[
              TextField(
                  controller: searchController,
                  onChanged: (value) => setState(() => search = value),
                  decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search_rounded),
                      labelText: 'Search visits',
                      hintText: 'Name, place, note, or YYYY-MM-DD')),
              const SizedBox(height: 14),
              Wrap(spacing: 8, runSpacing: 8, children: [
                _filter('All visits', false),
                _filter('Unknown', true),
                FilterChip(
                    label: const Text('With notes'),
                    selected: notesOnly,
                    onSelected: (selected) =>
                        setState(() => notesOnly = selected)),
                FilterChip(
                    label: const Text('Multiple photos'),
                    selected: multiPhotoOnly,
                    onSelected: (selected) =>
                        setState(() => multiPhotoOnly = selected)),
                FilterChip(
                    label: const Text('This week'),
                    selected: thisWeekOnly,
                    onSelected: (selected) =>
                        setState(() => thisWeekOnly = selected)),
                ActionChip(
                    avatar: const Icon(Icons.swap_vert_rounded, size: 18),
                    label: Text(oldestFirst ? 'Oldest first' : 'Newest first'),
                    onPressed: () =>
                        setState(() => oldestFirst = !oldestFirst)),
              ]),
              const SizedBox(height: 10),
              Text(
                  '${visits.length} matching ${visits.length == 1 ? 'visit' : 'visits'}',
                  style: FloraType.caption),
              const SizedBox(height: 18),
              if (visits.isEmpty)
                Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      Text('No visits match these filters.',
                          style: FloraType.body),
                      const SizedBox(height: 8),
                      TextButton(
                          onPressed: clearFilters,
                          child: const Text('Clear filters')),
                    ]))
              else ...[
                Text(oldestFirst ? 'First page' : 'Latest page',
                    style: FloraType.title),
                const SizedBox(height: 14),
                featured!,
                if (visits.length > 1) ...[
                  const SizedBox(height: 28),
                  Text(oldestFirst ? 'Later pages' : 'Earlier pages',
                      style: FloraType.title),
                ],
              ],
            ],
          ]))),
      SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          sliver: SliverList.builder(
              itemCount: visits.length > 1 ? visits.length - 1 : 0,
              itemBuilder: (context, index) {
                final visit = visits[index + 1];
                final plant = widget.state.plantById(visit.plantId)!;
                return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: _VisitRow(
                        visit: visit,
                        plant: plant,
                        onOpenVisit: () => openVisit(visit),
                        onOpenPlant: () => openPlant(plant)));
              })),
    ]);
  }

  Widget _filter(String label, bool selectedValue) {
    final selected = unknownOnly == selectedValue;
    return Material(
        color: selected ? FloraPalette.ink : FloraPalette.surface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
            onTap: () => setState(() => unknownOnly = selectedValue),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                child: Text(label,
                    style: FloraType.body.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : FloraPalette.ink)))));
  }
}

class _EmptyJournal extends StatelessWidget {
  const _EmptyJournal({required this.onAddPlant});
  final Future<void> Function() onAddPlant;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
        decoration: BoxDecoration(
            color: FloraPalette.lilac, borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Center(
              child: FloraCutout('scrap_leaf_cutout.png',
                  width: 190, height: 230, angle: -7)),
          Text('No plants yet.', style: FloraType.title),
          const SizedBox(height: 8),
          Text('Take a photo to start your field journal.',
              style: FloraType.body.copyWith(color: FloraPalette.muted)),
          const SizedBox(height: 18),
          FilledButton.icon(
              onPressed: onAddPlant,
              style: FilledButton.styleFrom(
                  backgroundColor: FloraPalette.lime,
                  foregroundColor: FloraPalette.ink),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Add your first plant')),
        ]),
      );
}

class _FeaturedVisitCard extends StatelessWidget {
  const _FeaturedVisitCard(
      {required this.visit,
      required this.plant,
      required this.onOpenVisit,
      required this.onOpenPlant});
  final Observation visit;
  final PersonalPlant plant;
  final VoidCallback onOpenVisit;
  final VoidCallback onOpenPlant;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(visit.createdAt.toLocal());
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Semantics(
        button: true,
        label: 'Open $date visit of ${plant.displayName}',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onOpenVisit,
            child: FloraPaperPhoto(
              tape: true,
              angle: -.7,
              caption:
                  '$date · ${visit.allImagePaths.length} ${visit.allImagePaths.length == 1 ? 'photo' : 'photos'}',
              child: AspectRatio(
                aspectRatio: 1.55,
                child: Image.file(File(visit.imagePath),
                    fit: BoxFit.cover,
                    cacheWidth: 1000,
                    errorBuilder: (_, __, ___) => const ColoredBox(
                        color: FloraPalette.mint,
                        child: Icon(Icons.broken_image_outlined))),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(plant.displayName, style: FloraType.title),
      if (visit.notes.trim().isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(visit.notes.trim(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: FloraType.body.copyWith(color: FloraPalette.muted)),
      ],
      Row(children: [
        if (plant.placeLabel.isNotEmpty)
          Expanded(
              child: Text(plant.placeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FloraType.caption))
        else
          const Spacer(),
        TextButton(onPressed: onOpenPlant, child: const Text('Plant page')),
      ]),
    ]);
  }
}

class _VisitRow extends StatelessWidget {
  const _VisitRow(
      {required this.visit,
      required this.plant,
      required this.onOpenVisit,
      required this.onOpenPlant});
  final Observation visit;
  final PersonalPlant plant;
  final VoidCallback onOpenVisit;
  final VoidCallback onOpenPlant;

  @override
  Widget build(BuildContext context) {
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(visit.createdAt.toLocal());
    return FloraPaperSlip(
        child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpenVisit,
        child: Row(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Image.file(File(visit.imagePath),
                  width: 78,
                  height: 78,
                  fit: BoxFit.cover,
                  cacheWidth: 240,
                  errorBuilder: (_, __, ___) => const SizedBox(
                      width: 78,
                      height: 78,
                      child: Icon(Icons.broken_image_outlined)))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(date, style: FloraType.caption),
                Text(plant.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        FloraType.body.copyWith(fontWeight: FontWeight.w800)),
                Text(
                    visit.notes.trim().isEmpty
                        ? '${visit.allImagePaths.length} ${visit.allImagePaths.length == 1 ? 'photo' : 'photos'}'
                        : visit.notes.trim(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FloraType.caption),
              ])),
          IconButton(
              tooltip: 'Open ${plant.displayName} plant page',
              onPressed: onOpenPlant,
              icon: const Icon(Icons.arrow_outward_rounded,
                  color: FloraPalette.signal)),
        ]),
      ),
    ));
  }
}

class PersonalPlantPage extends StatefulWidget {
  const PersonalPlantPage(
      {super.key,
      required this.plantId,
      required this.onChanged,
      required this.onAddVisit,
      required this.onOpenVisit});
  final String plantId;
  final Future<void> Function() onChanged;
  final Future<void> Function(PersonalPlant) onAddVisit;
  final Future<dynamic> Function(Observation) onOpenVisit;

  @override
  State<PersonalPlantPage> createState() => _PersonalPlantPageState();
}

class _PersonalPlantPageState extends State<PersonalPlantPage> {
  PersonalPlant? plant;
  bool loading = true;
  bool pinBusy = false;
  String? pinError;
  String? compareBeforeId;
  String? compareAfterId;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final next =
        (await GameStore.instance.snapshot()).plantById(widget.plantId);
    if (mounted)
      setState(() {
        plant = next;
        loading = false;
      });
  }

  Future<void> changePin({required bool remove}) async {
    if (pinBusy) return;
    setState(() {
      pinBusy = true;
      pinError = null;
    });
    try {
      final pin =
          remove ? null : await const PlantPinService().captureApproximatePin();
      await GameStore.instance.updatePlantPin(widget.plantId, pin);
      await widget.onChanged();
      await reload();
    } on PlantPinException catch (error) {
      if (mounted) setState(() => pinError = error.message);
    } catch (_) {
      if (mounted)
        setState(() => pinError = 'Could not update the pin. Try again.');
    } finally {
      if (mounted) setState(() => pinBusy = false);
    }
  }

  Future<void> openPin() async {
    final pin = plant?.pin;
    if (pin == null) return;
    try {
      await const PlantPinService().openMap(pin);
    } on PlantPinException catch (error) {
      if (mounted) setState(() => pinError = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final current = plant;
    if (current == null)
      return Scaffold(
          appBar: AppBar(),
          body: const Center(
              child: Text('This plant is no longer in your journal.')));
    final beforeVisit = current.visits.isEmpty
        ? null
        : current.visits.firstWhere((visit) => visit.id == compareBeforeId,
            orElse: () => current.visits.last);
    final afterVisit = current.visits.isEmpty
        ? null
        : current.visits.firstWhere((visit) => visit.id == compareAfterId,
            orElse: () => current.visits.first);
    return Scaffold(
      appBar: AppBar(
          title: Text('Plant journal',
              style: FloraType.title.copyWith(fontSize: 21)),
          actions: [
            IconButton(
                tooltip: 'Edit plant details',
                onPressed: () async {
                  await showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => _EditPlantSheet(
                          plant: current,
                          onSaved: () async {
                            await widget.onChanged();
                            await reload();
                          }));
                },
                icon: const Icon(Icons.edit_outlined)),
          ]),
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (current.latestVisit != null)
            Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FloraPaperPhoto(
                    tape: true,
                    child: AspectRatio(
                        aspectRatio: 1.1,
                        child: Image.file(File(current.latestVisit!.imagePath),
                            fit: BoxFit.cover,
                            cacheWidth: 1200,
                            errorBuilder: (_, __, ___) => const Center(
                                child: Icon(Icons.broken_image_outlined)))))),
          Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FloraStamp('FIELD RECORD'),
                    const SizedBox(height: 8),
                    Text(current.displayName, style: FloraType.display),
                    if (current.nickname.isNotEmpty)
                      Text(current.plantLabel,
                          style: const TextStyle(
                              fontSize: 16, color: FloraPalette.muted)),
                    if (current.placeLabel.isNotEmpty)
                      Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(children: [
                            const Icon(Icons.place_outlined, size: 18),
                            const SizedBox(width: 4),
                            Flexible(child: Text(current.placeLabel))
                          ])),
                    const SizedBox(height: 12),
                    Text(
                        current.pin == null
                            ? 'No location pin saved'
                            : 'Approximate pin: ${current.pin!.label}',
                        style: const TextStyle(color: FloraPalette.muted)),
                    const SizedBox(height: 8),
                    Wrap(spacing: 8, runSpacing: 4, children: [
                      OutlinedButton.icon(
                          onPressed:
                              pinBusy ? null : () => changePin(remove: false),
                          icon: const Icon(Icons.add_location_alt_outlined),
                          label: Text(current.pin == null
                              ? 'Add approximate pin'
                              : 'Update pin')),
                      if (current.pin != null) ...[
                        TextButton(
                            onPressed: pinBusy ? null : openPin,
                            child: const Text('Open map')),
                        TextButton(
                            onPressed:
                                pinBusy ? null : () => changePin(remove: true),
                            child: const Text('Remove pin')),
                      ],
                    ]),
                    if (pinBusy) const LinearProgressIndicator(),
                    const Text(
                        'Location is optional. A map opens outside FLORA with the rounded area.',
                        style:
                            TextStyle(color: FloraPalette.muted, fontSize: 12)),
                    if (pinError != null)
                      Text(pinError!,
                          style: const TextStyle(color: FloraPalette.coral)),
                    const SizedBox(height: 10),
                    Text(
                        '${current.visits.length} ${current.visits.length == 1 ? 'visit' : 'visits'} · Named by you',
                        style: const TextStyle(color: FloraPalette.muted)),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                        onPressed: () async {
                          await widget.onAddVisit(current);
                          await reload();
                        },
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Add a visit'),
                        style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(54))),
                    if (current.visits.length > 1) ...[
                      const SizedBox(height: 28),
                      Row(children: [
                        const Expanded(
                            child: Text('THEN & NOW',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                    color: FloraPalette.forest,
                                    letterSpacing: 1))),
                        TextButton(
                            onPressed: () => setState(() {
                                  compareBeforeId = null;
                                  compareAfterId = null;
                                }),
                            child: const Text('First & latest')),
                      ]),
                      const SizedBox(height: 6),
                      const Text('Pick two visits to see what changed.',
                          style: TextStyle(color: FloraPalette.muted)),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: _ComparePicker(
                                label: 'BEFORE',
                                visits: current.visits,
                                selectedId: beforeVisit!.id,
                                onChanged: (id) =>
                                    setState(() => compareBeforeId = id))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _ComparePicker(
                                label: 'AFTER',
                                visits: current.visits,
                                selectedId: afterVisit!.id,
                                onChanged: (id) =>
                                    setState(() => compareAfterId = id))),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                            child: _CompareVisit(
                                label: 'BEFORE',
                                visit: beforeVisit,
                                onTap: () async {
                                  await widget.onOpenVisit(beforeVisit);
                                  await reload();
                                })),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _CompareVisit(
                                label: 'AFTER',
                                visit: afterVisit,
                                onTap: () async {
                                  await widget.onOpenVisit(afterVisit);
                                  await reload();
                                })),
                      ]),
                    ],
                    const SizedBox(height: 26),
                    const Text('VISIT HISTORY', style: FloraType.caption),
                  ])),
        ])),
        SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
            sliver: SliverList.builder(
                itemCount: current.visits.length,
                itemBuilder: (context, index) {
                  final visit = current.visits[index];
                  final date = visit.createdAt.toLocal();
                  return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(8),
                          child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () async {
                                await widget.onOpenVisit(visit);
                                await reload();
                              },
                              child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Row(children: [
                                    ClipRRect(
                                        borderRadius: BorderRadius.circular(5),
                                        child: Image.file(File(visit.imagePath),
                                            width: 74,
                                            height: 74,
                                            fit: BoxFit.cover,
                                            cacheWidth: 222,
                                            errorBuilder: (_, __, ___) =>
                                                const SizedBox(
                                                    width: 74,
                                                    height: 74,
                                                    child: Icon(Icons
                                                        .broken_image_outlined)))),
                                    const SizedBox(width: 14),
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text(
                                              '${date.day}/${date.month}/${date.year}',
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 16)),
                                          Text(
                                              visit.notes.isEmpty
                                                  ? '${visit.allImagePaths.length} photo'
                                                  : visit.notes,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  color: FloraPalette.muted)),
                                        ])),
                                    const Icon(Icons.chevron_right_rounded),
                                  ])))));
                })),
      ]),
    );
  }
}

class _ComparePicker extends StatelessWidget {
  const _ComparePicker(
      {required this.label,
      required this.visits,
      required this.selectedId,
      required this.onChanged});
  final String label;
  final List<Observation> visits;
  final String selectedId;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: InputDecoration(
            labelText: label,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4)),
        child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
          value: selectedId,
          isExpanded: true,
          items: visits
              .map((visit) => DropdownMenuItem(
                    value: visit.id,
                    child: Text(
                        MaterialLocalizations.of(context)
                            .formatMediumDate(visit.createdAt.toLocal()),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (id) {
            if (id != null) onChanged(id);
          },
        )),
      );
}

class _CompareVisit extends StatelessWidget {
  const _CompareVisit(
      {required this.label, required this.visit, required this.onTap});
  final String label;
  final Observation visit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final date = visit.createdAt.toLocal();
    return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: onTap,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AspectRatio(
                  aspectRatio: 1,
                  child: Image.file(File(visit.imagePath),
                      fit: BoxFit.cover,
                      cacheWidth: 480,
                      errorBuilder: (_, __, ___) => const Center(
                          child: Icon(Icons.broken_image_outlined)))),
              Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label,
                            style: const TextStyle(
                                color: FloraPalette.forest,
                                fontWeight: FontWeight.w900,
                                fontSize: 11,
                                letterSpacing: 1)),
                        Text('${date.day}/${date.month}/${date.year}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ])),
            ])));
  }
}

class _EditPlantSheet extends StatefulWidget {
  const _EditPlantSheet({required this.plant, required this.onSaved});
  final PersonalPlant plant;
  final Future<void> Function() onSaved;
  @override
  State<_EditPlantSheet> createState() => _EditPlantSheetState();
}

class _EditPlantSheetState extends State<_EditPlantSheet> {
  late final TextEditingController custom =
      TextEditingController(text: widget.plant.customName);
  late final TextEditingController nickname =
      TextEditingController(text: widget.plant.nickname);
  late final TextEditingController place =
      TextEditingController(text: widget.plant.placeLabel);
  String? speciesId;
  bool saving = false;
  String? error;

  @override
  void initState() {
    super.initState();
    speciesId = widget.plant.speciesId;
  }

  @override
  void dispose() {
    custom.dispose();
    nickname.dispose();
    place.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await GameStore.instance.updatePersonalPlant(widget.plant.id,
          speciesId: speciesId,
          customName: custom.text,
          nickname: nickname.text,
          placeLabel: place.text);
      await widget.onSaved();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        setState(() => error = 'Could not save these details. Try again.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
      child: Padding(
          padding: EdgeInsets.fromLTRB(
              20, 8, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
          child: SingleChildScrollView(
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('Edit plant',
                    style:
                        TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text(
                    'Names stay your choice. Model suggestions, when available, are not verified identifications.',
                    style: TextStyle(color: FloraPalette.muted)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                    initialValue: speciesId ?? '',
                    decoration:
                        const InputDecoration(labelText: 'Sample catalog name'),
                    items: [
                      const DropdownMenuItem(
                          value: '', child: Text('None / personal name')),
                      ...seedSpecies.map((s) => DropdownMenuItem(
                          value: s.id, child: Text(s.commonName)))
                    ],
                    onChanged: (value) =>
                        setState(() => speciesId = value == '' ? null : value)),
                const SizedBox(height: 10),
                if (speciesId == null)
                  TextField(
                      controller: custom,
                      maxLength: 80,
                      decoration: const InputDecoration(
                          labelText: 'Your plant name',
                          hintText: 'Unknown plant')),
                TextField(
                    controller: nickname,
                    maxLength: 60,
                    decoration: const InputDecoration(
                        labelText: 'Nickname (optional)')),
                TextField(
                    controller: place,
                    maxLength: 80,
                    decoration: const InputDecoration(
                        labelText: 'Place note (optional)')),
                const Text(
                    'Place is written by you. An optional approximate pin can be managed on the plant page.',
                    style: TextStyle(color: FloraPalette.muted, fontSize: 13)),
                if (error != null)
                  Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(error!,
                          style: const TextStyle(color: Colors.red))),
                const SizedBox(height: 16),
                FilledButton(
                    onPressed: saving ? null : save,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52)),
                    child: Text(saving ? 'Saving…' : 'Save details')),
              ]))));
}
