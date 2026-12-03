import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flora/data/game_store.dart';
import 'package:flora/data/app_preferences.dart';
import 'package:flora/features/journal/personal_journal_page.dart';
import 'package:flora/features/plantdex/plantdex_page.dart';
import 'package:flora/features/profile/field_profile_page.dart';
import 'package:flora/features/quests/progress_page.dart';

void main() {
  const empty = GameSnapshot(
    observations: [],
    plants: [],
    unlockedIds: {},
    xp: 0,
    achievements: {},
    dailyProgress: 0,
    weeklyProgress: 0,
    dailyClaimed: false,
    weeklyClaimed: false,
  );

  for (final page in ['Plantdex', 'Journal', 'Quests', 'Profile']) {
    testWidgets('$page fits a narrow screen with larger text', (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 720));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!),
          home: page == 'Plantdex'
              ? PlantdexPage(
                  state: empty,
                  onAddPlant: () {},
                  onOpenPlant: (_) {},
                )
              : page == 'Journal'
                  ? PersonalJournalPage(
                      state: empty,
                      onChanged: () async {},
                      onAddPlant: () async {},
                      onAddVisit: (_) async {},
                      onOpenVisit: (_) async {},
                    )
                  : page == 'Quests'
                      ? ProgressPage(state: empty, onClaim: (_) {})
                      : FieldProfilePage(
                          state: empty,
                          preferences: const AppPreferences(),
                          onPreferencesChanged: (_) async {},
                          onRestored: () async {},
                          onJournal: () {},
                          onSettings: () {},
                        )));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
