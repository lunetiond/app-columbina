import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

enum ClickSound { panel, icon }

abstract final class AudioService {
  static const String alarmAsset = 'assets/audio/audio-alarm.mp3';
  static const String panelClickAsset =
      'assets/audio/audio-click-panel.mp3';
  static const String iconClickAsset = 'assets/audio/audio-click-icon.mp3';

  static bool _enabled = !_isTestEnvironment;
  static bool get enabled => _enabled;

  @visibleForTesting
  static void setEnabled(bool value) => _enabled = value;

  static bool get _isTestEnvironment =>
      Platform.environment['FLUTTER_TEST'] == 'true';

  static final Map<String, String> _resolvedAssets = {};
  static final List<AudioPlayer> _activeAlarms = [];
  static AudioPlayer? _panelPlayer;
  static AudioPlayer? _iconPlayer;

  static AudioPlayer _newPlayer() => AudioPlayer();

  static String _assetFor(ClickSound sound) =>
      sound == ClickSound.panel ? panelClickAsset : iconClickAsset;

  static Future<String> _resolveAsset(String asset) async {
    final cached = _resolvedAssets[asset];
    if (cached != null && File(cached).existsSync()) return cached;
    final data = await rootBundle.load(asset);
    final dir = Directory('${Directory.systemTemp.path}/app_columbina_audio');
    await dir.create(recursive: true);
    final file = File('${dir.path}/${asset.split('/').last}');
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    _resolvedAssets[asset] = file.path;
    return file.path;
  }

  static Future<AudioPlayer> _prepareClickPlayer(ClickSound sound) async {
    final player = sound == ClickSound.panel
        ? (_panelPlayer ??= _newPlayer())
        : (_iconPlayer ??= _newPlayer());
    if (player.source == null) {
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(
        DeviceFileSource(await _resolveAsset(_assetFor(sound))),
      );
    }
    return player;
  }

  static Future<void> warmUp() async {
    if (!_enabled) return;
    try {
      await _prepareClickPlayer(ClickSound.panel);
      await _prepareClickPlayer(ClickSound.icon);
    } catch (error) {
      debugPrint('AudioService.warmUp failed: $error');
    }
  }

  static void playClick(ClickSound sound) {
    if (!_enabled) return;
    unawaited(_playClick(sound));
  }

  static Future<void> _playClick(ClickSound sound) async {
    try {
      final player = await _prepareClickPlayer(sound);
      if (player.state == PlayerState.playing) {
        await player.stop();
      } else {
        await player.seek(Duration.zero);
      }
      await player.resume();
    } catch (error) {
      debugPrint('AudioService.playClick(${sound.name}) failed: $error');
    }
  }

  static Future<void> playAlarm() async {
    if (!_enabled) return;
    try {
      final player = _newPlayer();
      _activeAlarms.add(player);
      late final StreamSubscription<void> subscription;
      subscription = player.onPlayerComplete.listen((_) async {
        await subscription.cancel();
        _activeAlarms.remove(player);
        await player.dispose();
      });
      await player.setVolume(1);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setSource(
        DeviceFileSource(await _resolveAsset(alarmAsset)),
      );
      await player.resume();
    } catch (error) {
      debugPrint('AudioService.playAlarm failed: $error');
    }
  }

  /// Stops every alarm sound that is currently playing (snooze/close actions).
  static Future<void> stopAlarm() async {
    if (_activeAlarms.isEmpty) return;
    final players = List<AudioPlayer>.from(_activeAlarms);
    _activeAlarms.clear();
    for (final player in players) {
      try {
        await player.stop();
        await player.dispose();
      } catch (_) {}
    }
  }

  static Future<void> dispose() async {
    final players = [
      ..._activeAlarms,
      if (_panelPlayer != null) _panelPlayer!,
      if (_iconPlayer != null) _iconPlayer!,
    ];
    _activeAlarms.clear();
    _panelPlayer = null;
    _iconPlayer = null;
    for (final player in players) {
      try {
        await player.dispose();
      } catch (_) {}
    }
  }
}
