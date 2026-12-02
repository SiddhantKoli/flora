import 'package:flutter/material.dart';

import '../../data/app_preferences.dart';
import '../../data/game_store.dart';
import '../../ui/flora_design.dart';
import '../../ui/flora_scrapbook.dart';
import '../backup/backup_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage(
      {super.key,
      required this.state,
      required this.preferences,
      required this.onPreferencesChanged,
      required this.onDataChanged,
      required this.onClearData});
  final GameSnapshot state;
  final AppPreferences preferences;
  final Future<void> Function(AppPreferences) onPreferencesChanged;
  final Future<void> Function() onDataChanged;
  final Future<void> Function() onClearData;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late AppPreferences preferences = widget.preferences;
  bool busy = false;
  String? error;

  Future<void> change(AppPreferences next) async {
    setState(() {
      preferences = next;
      error = null;
    });
    try {
      await widget.onPreferencesChanged(next);
    } catch (_) {
      if (mounted)
        setState(() {
          preferences = widget.preferences;
          error = 'Could not save this setting.';
        });
    }
  }

  Future<void> clear() async {
    final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('Delete local FLORA data?'),
              content: Text(
                  'This removes ${widget.state.plants.length} plants, '
                  '${widget.state.observations.length} visits, saved photos, XP, badges, and your profile on this phone. '
                  'Export a backup first if you want to keep them. This cannot be undone.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Cancel')),
                FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Delete everything')),
              ],
            ));
    if (confirmed != true || !mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await widget.onClearData();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted)
        setState(() => error = 'Could not clear all local data. Try again.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text('Settings',
                style: FloraType.title.copyWith(fontSize: 21))),
        body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            children: [
              Row(children: [
                const Expanded(
                    child: Text('Your space.\nYour pace.',
                        style: FloraType.display)),
                const FloraCutout('scrap_leaf_cutout.png',
                    width: 105, height: 135, angle: 8),
              ]),
              const SizedBox(height: 10),
              Text('A few useful controls for your field journal.',
                  style: FloraType.body.copyWith(color: FloraPalette.muted)),
              const SizedBox(height: 14),
              const Align(
                  alignment: Alignment.centerLeft,
                  child: FloraStamp('SET IT YOUR WAY')),
              const SizedBox(height: 30),
              const _Heading('Make it comfortable'),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Larger text'),
                  subtitle: const Text('Use at least 118% text size in FLORA.'),
                  value: preferences.largeText,
                  onChanged: busy
                      ? null
                      : (value) =>
                          change(preferences.copyWith(largeText: value))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reduce motion'),
                  subtitle: const Text('Skip optional entrance animations.'),
                  value: preferences.reducedMotion,
                  onChanged: busy
                      ? null
                      : (value) =>
                          change(preferences.copyWith(reducedMotion: value))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Touch feedback'),
                  subtitle: const Text(
                      'Vibrate gently for camera and quest actions.'),
                  value: preferences.haptics,
                  onChanged: busy
                      ? null
                      : (value) =>
                          change(preferences.copyWith(haptics: value))),
              SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Camera sound'),
                  subtitle: const Text(
                      'Play a small system click when taking a photo.'),
                  value: preferences.cameraSound,
                  onChanged: busy
                      ? null
                      : (value) =>
                          change(preferences.copyWith(cameraSound: value))),
              const Divider(height: 42, color: FloraPalette.line),
              const _Heading('Photos & privacy'),
              const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.camera_alt_outlined),
                  title: Text('Camera access'),
                  subtitle: Text(
                      'FLORA asks for camera access when you add a plant or visit. If denied, allow it in Android Settings → Apps → FLORA → Permissions. Gallery imports are off.')),
              const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.lock_outline_rounded),
                  title: Text('Stored on this phone'),
                  subtitle: Text(
                      'Your journal photos, names, notes, approximate pins, and progress stay in local app storage. If you request plant suggestions, up to five original photos are sent to Pl@ntNet through FLORA’s proxy; pins are not sent. There is no account or cloud journal sync. Uninstalling can remove local data.')),
              const ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.location_on_outlined),
                  title: Text('Optional location pin'),
                  subtitle: Text(
                      'Place labels are typed by you. FLORA asks for approximate location only if you tap Add pin. It stores a rounded area with your plant and includes it in exported backups. Opening a map sends that rounded area to the map app. You can remove a pin from the plant page.')),
              const Divider(height: 42, color: FloraPalette.line),
              const _Heading('Your data'),
              OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => BackupPage(
                                  onRestored: widget.onDataChanged))),
                  icon: const Icon(Icons.save_alt_rounded),
                  label: const Text('Export or restore journal')),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                  onPressed: busy ? null : clear,
                  style: OutlinedButton.styleFrom(
                      foregroundColor: FloraPalette.coral),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete local data')),
              if (error != null)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(error!,
                        style: const TextStyle(color: FloraPalette.coral))),
            ]),
      );
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(label, style: FloraType.title.copyWith(fontSize: 22)));
}
