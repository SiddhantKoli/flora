import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flora/data/game_store.dart';
import 'package:flora/data/observation.dart';
import 'package:flora/data/personal_plant.dart';
import 'package:flora/features/journal/personal_journal_page.dart';

void main() {
  testWidgets('journal filters visits with notes and clears empty results',
      (tester) async {
    final now = DateTime.now();
    final noted = Observation(
        id: 'noted',
        plantId: 'plant',
        imagePath: 'missing.jpg',
        createdAt: now,
        status: 'unknown',
        notes: 'New leaf');
    final plain = Observation(
        id: 'plain',
        plantId: 'plant',
        imagePath: 'missing-2.jpg',
        createdAt: now.subtract(const Duration(days: 30)),
        status: 'unknown');
    final state = GameSnapshot(
        observations: [noted, plain],
        plants: [
          PersonalPlant(id: 'plant', createdAt: now, visits: [noted, plain])
        ],
        unlockedIds: const {},
        xp: 0,
        achievements: const {},
        dailyProgress: 0,
        weeklyProgress: 0,
        dailyClaimed: false,
        weeklyClaimed: false);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: PersonalJournalPage(
                state: state,
                onChanged: () async {},
                onAddPlant: () async {},
                onAddVisit: (_) async {},
                onOpenVisit: (_) async {}))));
    await tester.pumpAndSettle();
    expect(find.text('2 matching visits'), findsOneWidget);
    await tester.tap(find.text('With notes'));
    await tester.pumpAndSettle();
    expect(find.text('1 matching visit'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no such plant');
    await tester.pumpAndSettle();
    expect(find.text('0 matching visits'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    await tester.pumpAndSettle();
    expect(find.text('2 matching visits'), findsOneWidget);
  });
}
