import 'dart:async';
import 'dart:io' show File;
import 'dart:math' as math;
import 'dart:ui' show AppLifecycleState;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../resources/resource_pack_store.dart';
import '../theme/putar_theme.dart';

/// Sumber audio untuk jalur aset relatif terhadap `assets/`: memakai berkas
/// hasil resource pack bila ada, atau aset bawaan APK bila belum dioverride.
Source audioSourceForAsset(String relAssetPath) {
  final localPath = ResourcePackStore.instance.localPathForAsset(relAssetPath);
  if (localPath != null) return DeviceFileSource(localPath);
  return AssetSource(relAssetPath);
}

/// Spesifikasi aset musik latar (`bgm.wav`) yang diputar pada pemutar loop
/// terpisah dari 23 efek suara resmi.
class BgmSfxSpec {
  const BgmSfxSpec();

  static const String fileName = 'bgm.wav';

  /// Jalur dasar relatif terhadap folder `assets/`.
  String get assetPath => 'audio/$fileName';

  /// Jalur aset relatif berdasarkan paket suara aktif.
  String assetPathForPack(String soundPackId) {
    final normalized = SoundService.normalizeSoundPackId(soundPackId);
    return 'audio/$normalized/$fileName';
  }

  /// Apakah paket suara memiliki berkas `bgm.wav`.
  bool hasForPack(String soundPackId) =>
      SoundService.packHasBgm(SoundService.normalizeSoundPackId(soundPackId));
}

/// 23 Suara Resmi Pentatonik C (Kalimba Kayu) sesuai UPDATE_1_PERMAINAN_DAN_SUARA.md
enum Sfx {
  splashJingle('audio/splash_jingle.wav'),
  wheelTick1('audio/wheel_tick_1.wav'),
  wheelTick2('audio/wheel_tick_2.wav'),
  wheelTick3('audio/wheel_tick_3.wav'),
  wheelSpin('audio/wheel_spin.wav'),
  wheelLand('audio/wheel_land.wav'),
  diceRoll('audio/dice_roll.wav'),
  diceLand('audio/dice_land.wav'),
  capsuleCrank('audio/capsule_crank.wav'),
  capsuleDrop('audio/capsule_drop.wav'),
  capsuleOpen('audio/capsule_open.wav'),
  envelopeShuffle('audio/envelope_shuffle.wav'),
  envelopeOpen('audio/envelope_open.wav'),
  winLolos('audio/win_lolos.wav'),
  overBudget('audio/over_budget.wav'),
  coinRecord('audio/coin_record.wav'),
  notifWarning('audio/notif_warning.wav'),
  notifReminder('audio/notif_reminder.wav'),
  uiTap('audio/ui_tap.wav'),
  coinFlip('audio/coin_flip.wav'),
  coinLand('audio/coin_land.wav'),
  coinDouble('audio/coin_double.wav'),
  coinHalve('audio/coin_halve.wav');

  final String assetPath;
  const Sfx(this.assetPath);

  /// Spesifikasi musik latar loop (bukan anggota ke-24 dari [Sfx.values]).
  static const BgmSfxSpec bgm = BgmSfxSpec();

  /// Nama berkas WAV dasar (misalnya `splash_jingle.wav`).
  String get fileName => assetPath.split('/').last;

  /// Jalur aset relatif berdasarkan paket suara aktif
  /// (`pasar_malam`, `kucing`, `sakura`, atau `samurai`).
  String assetPathForPack(String soundPackId) {
    final normalized = SoundService.normalizeSoundPackId(soundPackId);
    return 'audio/$normalized/$fileName';
  }
}

/// Model Pengaturan Suara & Getaran
class SoundSettings {
  final bool soundEnabled;
  final bool vibrationEnabled;
  final double volume;
  final bool bgmEnabled;

  const SoundSettings({
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.volume = 1.0,
    this.bgmEnabled = false,
  });

  SoundSettings copyWith({
    bool? soundEnabled,
    bool? vibrationEnabled,
    double? volume,
    bool? bgmEnabled,
  }) {
    return SoundSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      volume: volume ?? this.volume,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
    );
  }
}

/// Kontrak pemutar loop musik latar terpisah dari pemutar efek suara.
/// Implementasi produksi memakai [AudioPlayer] dengan id `pj_bgm`.
abstract class BgmPlayerHandle {
  Future<void> play(String assetPath, {required double volume});
  Future<void> setVolume(double volume);
  Future<void> stop();
  Future<void> dispose();
}

class _AudioPlayerBgmHandle implements BgmPlayerHandle {
  AudioPlayer? _player;

  AudioPlayer _ensurePlayer() =>
      _player ??= AudioPlayer(playerId: 'pj_bgm');

  @override
  Future<void> play(String assetPath, {required double volume}) async {
    final player = _ensurePlayer();
    await player.setPlayerMode(PlayerMode.mediaPlayer);
    await player.setAudioContext(SoundService._bgmAudioContext);
    await player.setReleaseMode(ReleaseMode.loop);
    await player.setVolume(volume);
    await player.play(
      audioSourceForAsset(assetPath),
      volume: volume,
      mode: PlayerMode.mediaPlayer,
    );
  }

  @override
  Future<void> setVolume(double volume) async {
    final player = _player;
    if (player != null) await player.setVolume(volume);
  }

  @override
  Future<void> stop() async {
    final player = _player;
    if (player != null) await player.stop();
  }

  @override
  Future<void> dispose() async {
    final player = _player;
    _player = null;
    if (player != null) await player.dispose();
  }
}

/// Dedicated Sound Player wrapper untuk memastikan nol-latensi dan 100% reliabilitas
class _DedicatedPlayer {
  final String id;
  final Sfx sfx;
  final AudioPlayer player;
  Timer? autoStopTimer;
  bool isPlaying = false;

  _DedicatedPlayer({
    required this.id,
    required this.sfx,
    required this.player,
  });
}

/// Service Audio Low-Latency dan Haptik Sinkron
/// Menggunakan SoundPool native Android dengan dedicated pre-buffered player per SFX.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  static const String _keySound = 'pj_sound_enabled';
  static const String _keyVibration = 'pj_vibration_enabled';
  static const String _keyVolume = 'pj_sound_volume';

  /// Kunci SharedPreferences untuk sakelar "Musik latar" (default mati).
  static const String bgmEnabledPrefsKey = 'pj_bgm_enabled';

  static final AudioContext _audioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
      options: const {AVAudioSessionOptions.mixWithOthers},
    ),
  );

  /// Konteks audio khusus musik latar: meminta fokus audio dan menghormati
  /// fokus dari aplikasi lain (pause otomatis saat panggilan/media lain).
  static final AudioContext _bgmAudioContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.gain,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.playback,
    ),
  );

  static const MethodChannel _audioManagerChannel =
      MethodChannel('com.putarjajan.putar_jajan/audio_manager');

  static const double bgmVolumeRatio = 0.25;
  static const double bgmDuckRatio = 0.4;
  static const Duration bgmFadeDuration = Duration(milliseconds: 800);
  static const Duration bgmDuckDuration = Duration(milliseconds: 1500);

  final ValueNotifier<SoundSettings> settingsNotifier =
      ValueNotifier<SoundSettings>(const SoundSettings());

  /// Notifier untuk status mute (kompatibilitas UI sakelar suara)
  final ValueNotifier<bool> isMutedNotifier = ValueNotifier<bool>(false);

  /// Map dedicated player per SFX
  final Map<Sfx, List<_DedicatedPlayer>> _players = {};
  final Map<Sfx, int> _playerIndices = {};

  final math.Random _rng = math.Random();
  int _lastTickIndex = -1;
  int _lastTickTime = 0;
  static const String defaultSoundPackId = 'pasar_malam';
  static const String kucingSoundPackId = 'kucing';
  static const String warungSenjaSoundPackId = 'warung_senja';
  static const String pantaiSantaiSoundPackId = 'pantai_santai';
  static const String arcadeRetroSoundPackId = 'arcade_retro';
  static const String batikSoganSoundPackId = 'batik_sogan';
  static const String sawahTeduhSoundPackId = 'sawah_teduh';
  static const String langitCandiSoundPackId = 'langit_candi';
  static const String sakuraSoundPackId = 'sakura';
  static const String samuraiSoundPackId = 'samurai';

  static const String _bellWav = 'bell.wav';
  static const String _ombakWav = 'ombak.wav';
  static const String _powerupWav = 'powerup.wav';
  static const String _gongAgengWav = 'gong_ageng.wav';
  static const String _burungWav = 'burung.wav';
  static const String _mangkukWav = 'mangkuk.wav';
  static const String _furinWav = 'furin.wav';
  static const String _gongWav = 'gong.wav';

  static const Map<String, List<String>> _extraAssetsByPack = {
    defaultSoundPackId: [
      'audio/pasar_malam/bgm.wav',
    ],
    kucingSoundPackId: [
      'audio/kucing/meow_1.wav',
      'audio/kucing/meow_2.wav',
      'audio/kucing/meow_3.wav',
      'audio/kucing/purr.wav',
      'audio/kucing/bgm.wav',
    ],
    warungSenjaSoundPackId: [
      'audio/warung_senja/bell.wav',
      'audio/warung_senja/bgm.wav',
    ],
    pantaiSantaiSoundPackId: [
      'audio/pantai_santai/ombak.wav',
      'audio/pantai_santai/bgm.wav',
    ],
    arcadeRetroSoundPackId: [
      'audio/arcade_retro/powerup.wav',
      'audio/arcade_retro/bgm.wav',
    ],
    batikSoganSoundPackId: [
      'audio/batik_sogan/gong_ageng.wav',
      'audio/batik_sogan/bgm.wav',
    ],
    sawahTeduhSoundPackId: [
      'audio/sawah_teduh/burung.wav',
      'audio/sawah_teduh/bgm.wav',
    ],
    langitCandiSoundPackId: [
      'audio/langit_candi/mangkuk.wav',
      'audio/langit_candi/bgm.wav',
    ],
    sakuraSoundPackId: [
      'audio/sakura/furin.wav',
      'audio/sakura/bgm.wav',
    ],
    samuraiSoundPackId: [
      'audio/samurai/gong.wav',
      'audio/samurai/bgm.wav',
    ],
  };

  /// Nama berkas suara pelengkap/ketuk maskot per paket (di luar 23 SFX & bgm).
  static const Map<String, String> mascotTapAssetByPack = {
    kucingSoundPackId: 'meow_1.wav', // acak 1..3 saat diputar
    warungSenjaSoundPackId: _bellWav,
    pantaiSantaiSoundPackId: _ombakWav,
    arcadeRetroSoundPackId: _powerupWav,
    batikSoganSoundPackId: _gongAgengWav,
    sawahTeduhSoundPackId: _burungWav,
    langitCandiSoundPackId: _mangkukWav,
    sakuraSoundPackId: _furinWav,
    samuraiSoundPackId: _gongWav,
  };

  static const Set<String> _packsWithBgm = {
    defaultSoundPackId,
    kucingSoundPackId,
    warungSenjaSoundPackId,
    pantaiSantaiSoundPackId,
    arcadeRetroSoundPackId,
    batikSoganSoundPackId,
    sawahTeduhSoundPackId,
    langitCandiSoundPackId,
    sakuraSoundPackId,
    samuraiSoundPackId,
  };

  /// Apakah paket suara memiliki berkas `bgm.wav`.
  static bool packHasBgm(String soundPackId) =>
      _packsWithBgm.contains(normalizeSoundPackId(soundPackId));

  /// Daftar aset ekstra (di luar 23 SFX) untuk sebuah paket suara.
  @visibleForTesting
  static List<String> extraAssetsForPack(String soundPackId) {
    final normalized = normalizeSoundPackId(soundPackId);
    return _extraAssetsByPack[normalized] ?? const <String>[];
  }

  /// Apakah paket punya suara pelengkap maskot (selain 23 SFX/bgm).
  static bool hasMascotTapSound(String soundPackId) =>
      mascotTapAssetByPack.containsKey(normalizeSoundPackId(soundPackId));

  /// Jalur aset relatif suara pelengkap maskot untuk sebuah paket.
  @visibleForTesting
  static String? mascotTapAssetForPack(String soundPackId) {
    final normalized = normalizeSoundPackId(soundPackId);
    final file = mascotTapAssetByPack[normalized];
    if (file == null) return null;
    return 'audio/$normalized/$file';
  }

  /// Menormalkan id paket suara ke nilai resmi.
  static String normalizeSoundPackId(String? soundPackId) {
    final raw = soundPackId?.trim().toLowerCase();
    return switch (raw) {
      kucingSoundPackId => kucingSoundPackId,
      warungSenjaSoundPackId => warungSenjaSoundPackId,
      pantaiSantaiSoundPackId => pantaiSantaiSoundPackId,
      arcadeRetroSoundPackId => arcadeRetroSoundPackId,
      batikSoganSoundPackId => batikSoganSoundPackId,
      sawahTeduhSoundPackId => sawahTeduhSoundPackId,
      langitCandiSoundPackId => langitCandiSoundPackId,
      sakuraSoundPackId => sakuraSoundPackId,
      samuraiSoundPackId => samuraiSoundPackId,
      _ => defaultSoundPackId,
    };
  }

  String _activeSoundPack = defaultSoundPackId;
  String? _loadedSoundPack;
  Future<void>? _activePackSwitch;

  DateTime? _lastMeowAt;
  static const Duration meowThrottle = Duration(milliseconds: 600);
  @visibleForTesting
  int meowTriggerCount = 0;
  @visibleForTesting
  int furinTriggerCount = 0;
  @visibleForTesting
  int gongTriggerCount = 0;
  String? _lastMascotSoundAsset;

  /// Aset suara ketuk maskot terakhir yang dipicu (khusus pengujian).
  @visibleForTesting
  String? get lastMascotSoundAsset => _lastMascotSoundAsset;

  DateTime? _lastPurrAt;
  static const Duration purrThrottle = Duration(milliseconds: 800);
  @visibleForTesting
  int purrTriggerCount = 0;

  bool _initialized = false;
  Future<void>? _initFuture;
  AudioPlayer? _splashMediaPlayer;
  AudioPlayer? _meowPlayer;
  AudioPlayer? _purrPlayer;
  AudioPlayer? _mascotExtraPlayer;
  BgmPlayerHandle? _bgmPlayer;
  Future<void>? _splashPrepareFuture;
  bool _splashPrepared = false;
  bool _splashPlayed = false;
  bool _globalAudioContextSet = false;

  // Status musik latar (pemutar loop terpisah dari efek).
  bool _splashCompleted = false;
  bool _appInForeground = true;
  bool _bgmActive = false;
  bool _bgmDucked = false;
  double _bgmCurrentVolume = 0.0;
  Timer? _bgmFadeTimer;
  Timer? _bgmDuckTimer;
  int _bgmEpoch = 0;

  /// Pengganti pemeriksaan media eksternal untuk pengujian.
  @visibleForTesting
  Future<bool> Function()? externalMusicActiveChecker;

  /// Pabrik pemutar BGM untuk pengujian deterministik tanpa platform channel.
  @visibleForTesting
  BgmPlayerHandle Function()? bgmPlayerFactoryForTest;

  @visibleForTesting
  int bgmStartCount = 0;
  @visibleForTesting
  int bgmStopCount = 0;
  @visibleForTesting
  int bgmDuckCount = 0;
  @visibleForTesting
  int bgmPlayerInstanceCount = 0;

  /// Paket suara tema yang sedang aktif.
  String get activeSoundPack => _activeSoundPack;

  /// Jalur aset efektif untuk `sfx` pada paket suara aktif saat ini.
  @visibleForTesting
  String resolveAssetPath(Sfx sfx) => sfx.assetPathForPack(_activeSoundPack);

  /// Jalur berkas lokal resource pack untuk `sfx` aktif (null bila bawaan).
  @visibleForTesting
  String? resolvedLocalAssetPath(Sfx sfx) =>
      ResourcePackStore.instance.localPathForAsset(resolveAssetPath(sfx));

  SoundSettings get settings => settingsNotifier.value;
  bool get isSoundEnabled => settingsNotifier.value.soundEnabled;
  bool get isVibrationEnabled => settingsNotifier.value.vibrationEnabled;
  bool get isMuted => !settingsNotifier.value.soundEnabled;
  double get masterVolume => settingsNotifier.value.volume;
  bool get isBgmEnabled => settingsNotifier.value.bgmEnabled;
  bool get isSplashJinglePrepared => _splashPrepared;

  /// Apakah musik latar sedang aktif (termasuk saat fade-in/duck).
  bool get isBgmPlaying => _bgmActive;

  /// Apakah musik latar sedang diturunkan ke 40% karena suara hasil.
  bool get isBgmDucked => _bgmDucked;

  /// Target volume musik latar sebelum duck: 25% dari volume efek.
  double get bgmTargetVolume =>
      (masterVolume * bgmVolumeRatio).clamp(0.0, 1.0).toDouble();

  /// Volume musik latar saat ini (khusus pengujian/pemantauan).
  @visibleForTesting
  double get currentBgmVolume => _bgmCurrentVolume;

  /// Apakah splash sudah selesai (musik latar hanya boleh mulai setelah splash).
  bool get isSplashCompleted => _splashCompleted;

  /// Apakah aplikasi sedang di latar depan.
  bool get isAppInForeground => _appInForeground;

  /// Apakah seluruh syarat memulai musik latar terpenuhi.
  bool get canPlayBgm =>
      _splashCompleted &&
      _appInForeground &&
      settingsNotifier.value.bgmEnabled &&
      isSoundEnabled &&
      packHasBgm(_activeSoundPack);

  AudioPlayer _createPlayerInstance(String id) {
    final p = AudioPlayer(playerId: id);
    p.setPlayerMode(PlayerMode.lowLatency).catchError((_) {});
    p.setAudioContext(_audioContext).catchError((_) {});
    p.setReleaseMode(ReleaseMode.stop).catchError((_) {});
    return p;
  }

  /// Pra-muat jingle splash menggunakan Android MediaPlayer sebelum runApp
  /// agar audio siap 100% tanpa race condition SoundPool saat cold start.
  Future<void> prepareSplashJingle({
    SharedPreferences? prefs,
    String? soundPackId,
  }) {
    if (soundPackId != null) {
      final normalized = normalizeSoundPackId(soundPackId);
      if (normalized != _activeSoundPack) {
        _activeSoundPack = normalized;
        _splashPrepared = false;
        _splashPrepareFuture = null;
        _splashMediaPlayer?.dispose().catchError((_) {});
        _splashMediaPlayer = null;
      }
    }
    if (_splashPrepared) return Future.value();
    return _splashPrepareFuture ??= _prepareSplashJingleInternal(prefs: prefs);
  }

  Future<void> _prepareSplashJingleInternal({SharedPreferences? prefs}) async {
    try {
      double effectiveVolume = 1.0;
      bool vibration = settingsNotifier.value.vibrationEnabled;
      bool bgmEnabled = settingsNotifier.value.bgmEnabled;
      try {
        final sp = prefs ?? await SharedPreferences.getInstance();
        vibration = sp.getBool(_keyVibration) ?? true;
        bgmEnabled = sp.getBool(bgmEnabledPrefsKey) ?? false;
        final savedVolume = sp.getDouble(_keyVolume) ?? 1.0;
        effectiveVolume = savedVolume <= 0.05 ? 1.0 : savedVolume;
        await sp.setBool(_keySound, true);
        if (savedVolume <= 0.05) {
          await sp.setDouble(_keyVolume, 1.0);
        }
      } catch (_) {}

      settingsNotifier.value = SoundSettings(
        soundEnabled: true,
        vibrationEnabled: vibration,
        volume: effectiveVolume,
        bgmEnabled: bgmEnabled,
      );
      isMutedNotifier.value = false;

      if (!_globalAudioContextSet) {
        try {
          await AudioPlayer.global.setAudioContext(_audioContext);
          _globalAudioContextSet = true;
        } catch (e) {
          debugPrint('[SoundService] Global AudioContext warning: $e');
        }
      }

      final ap = AudioPlayer(playerId: 'pj_splash_media');
      _splashMediaPlayer = ap;
      await ap.setPlayerMode(PlayerMode.mediaPlayer);
      await ap.setAudioContext(_audioContext);
      await ap.setReleaseMode(ReleaseMode.stop);
      await ap.setVolume(effectiveVolume);
      await ap.setSource(
        audioSourceForAsset(Sfx.splashJingle.assetPathForPack(_activeSoundPack)),
      );
      _splashPrepared = true;
    } catch (e) {
      _splashPrepared = false;
      debugPrint('[SoundService] prepareSplashJingle warning: $e');
    }
  }

  /// Putar jingle splash yang sudah di-prepare pada frame awal animasi splash
  Future<void> playPreparedSplashJingle({double volume = 1.0}) async {
    if (_splashPlayed) return;
    _splashPlayed = true;
    try {
      if (!_splashPrepared || _splashMediaPlayer == null) {
        await prepareSplashJingle();
      }
      if (!isSoundEnabled) return;

      final playVol = (volume * settingsNotifier.value.volume).clamp(0.0, 1.0);
      final ap = _splashMediaPlayer;
      if (ap != null && _splashPrepared) {
        try {
          await ap.setVolume(playVol);
          await ap.resume();
          return;
        } catch (_) {}
      }

      final fallback = ap ?? AudioPlayer(playerId: 'pj_splash_media');
      _splashMediaPlayer = fallback;
      await fallback.setReleaseMode(ReleaseMode.stop);
      await fallback.play(
        audioSourceForAsset(Sfx.splashJingle.assetPathForPack(_activeSoundPack)),
        volume: playVol,
        mode: PlayerMode.mediaPlayer,
      );
    } catch (e) {
      debugPrint('[SoundService] playPreparedSplashJingle fallback: $e');
    }
  }

  /// Alias kompatibilitas untuk memutar jingle splash seketika
  Future<void> prepareAndPlaySplashJingle({double volume = 1.0}) =>
      playPreparedSplashJingle(volume: volume);

  /// Inisialisasi dan pra-decode semua 23 suara ke Android SoundPool RAM C++ saat splash.
  Future<void> initialize({String? soundPackId}) {
    if (soundPackId != null) {
      _activeSoundPack = normalizeSoundPackId(soundPackId);
    }
    if (_initialized) {
      if (_loadedSoundPack != _activeSoundPack) {
        return setSoundPack(_activeSoundPack);
      }
      return Future.value();
    }
    return _initFuture ??= _doInitialize();
  }

  Future<void> _doInitialize() async {
    if (_initialized) return;

    try {
      bool vibration = true;
      double effectiveVolume = 1.0;
      bool bgmEnabled = settingsNotifier.value.bgmEnabled;

      try {
        final prefs = await SharedPreferences.getInstance();
        vibration = prefs.getBool(_keyVibration) ?? true;
        bgmEnabled = prefs.getBool(bgmEnabledPrefsKey) ?? false;
        final savedVolume = prefs.getDouble(_keyVolume) ?? 1.0;
        effectiveVolume = savedVolume <= 0.05 ? 1.0 : savedVolume;

        await prefs.setBool(_keySound, true);
        if (savedVolume <= 0.05) {
          await prefs.setDouble(_keyVolume, 1.0);
        }
      } catch (e) {
        debugPrint('[SoundService] SharedPreferences read fallback: $e');
      }

      settingsNotifier.value = SoundSettings(
        soundEnabled: true,
        vibrationEnabled: vibration,
        volume: effectiveVolume,
        bgmEnabled: bgmEnabled,
      );
      isMutedNotifier.value = false;

      if (!_globalAudioContextSet) {
        try {
          await AudioPlayer.global.setAudioContext(_audioContext);
          _globalAudioContextSet = true;
        } catch (e) {
          debugPrint('[SoundService] Global AudioContext warning: $e');
        }
      }

      await _cacheAndDecodePack(_activeSoundPack);
      _initialized = true;
      debugPrint(
        '[SoundService] Berhasil pra-decode 23 suara resmi ($_activeSoundPack) ke RAM SoundPool (suara=aktif, volume=$effectiveVolume)',
      );
    } catch (e) {
      debugPrint('[SoundService] Init fallback error: $e');
    }
  }

  /// Mengganti paket suara aktif (`pasar_malam`/`kucing`/`warung_senja`/
  /// `pantai_santai`/`arcade_retro`/`batik_sogan`/`sawah_teduh`/`langit_candi`/
  /// `sakura`/`samurai`) secara langsung, melepaskan buffer paket lama dan
  /// memuat ulang buffer paket baru secara seri. Musik latar dihentikan saat
  /// tema berganti.
  Future<void> setSoundPack(String soundPackId) async {
    final target = normalizeSoundPackId(soundPackId);
    while (_activePackSwitch != null) {
      try {
        await _activePackSwitch;
      } catch (_) {
        break;
      }
    }

    final packChanged = _activeSoundPack != target;
    final alreadyLoaded = !_initialized || _loadedSoundPack == target;
    if (!packChanged && alreadyLoaded) {
      return;
    }

    final switchFuture = _performSoundPackSwitch(target);
    _activePackSwitch = switchFuture;
    try {
      await switchFuture;
    } finally {
      if (identical(_activePackSwitch, switchFuture)) {
        _activePackSwitch = null;
      }
    }
    await _maybeStartBgm();
  }

  Future<void> _performSoundPackSwitch(String target) async {
    // Aturan BGM: berhenti saat ganti tema/paket suara.
    _stopBgm(immediate: true);
    _bgmPlayer?.dispose().catchError((_) {});
    _bgmPlayer = null;

    _activeSoundPack = target;
    _splashPrepared = false;
    _splashPrepareFuture = null;
    _splashMediaPlayer?.dispose().catchError((_) {});
    _splashMediaPlayer = null;

    if (_players.isNotEmpty || _loadedSoundPack != null) {
      await _disposeSfxPlayers();
    }
    if (target != kucingSoundPackId) {
      _meowPlayer?.dispose().catchError((_) {});
      _meowPlayer = null;
      _purrPlayer?.dispose().catchError((_) {});
      _purrPlayer = null;
    }
    _mascotExtraPlayer?.dispose().catchError((_) {});
    _mascotExtraPlayer = null;

    if (_initialized) {
      await _cacheAndDecodePack(target);
    }
  }

  /// Memuat ulang paket suara aktif setelah resource pack baru diterapkan.
  ///
  /// Bila SoundService belum selesai inisialisasi, buffer akan memakai sumber
  /// baru saat inisialisasi berikutnya.
  Future<void> refreshFromResourcePacks() async {
    while (_activePackSwitch != null) {
      try {
        await _activePackSwitch;
      } catch (_) {
        break;
      }
    }

    final target = _activeSoundPack;
    _splashPrepared = false;
    _splashPrepareFuture = null;
    _splashMediaPlayer?.dispose().catchError((_) {});
    _splashMediaPlayer = null;
    _meowPlayer?.dispose().catchError((_) {});
    _meowPlayer = null;
    _purrPlayer?.dispose().catchError((_) {});
    _purrPlayer = null;
    _mascotExtraPlayer?.dispose().catchError((_) {});
    _mascotExtraPlayer = null;

    if (!_initialized) {
      if (_players.isNotEmpty) await _disposeSfxPlayers();
      _loadedSoundPack = null;
      return;
    }

    final future = _performSoundPackSwitch(target);
    _activePackSwitch = future;
    try {
      await future;
    } finally {
      if (identical(_activePackSwitch, future)) _activePackSwitch = null;
    }
    await _maybeStartBgm();
  }

  Future<void> _cacheAndDecodePack(String packId) async {
    final normalized = normalizeSoundPackId(packId);
    final paths = <String>[
      ...Sfx.values.map((s) => s.assetPathForPack(normalized)),
      ...?_extraAssetsByPack[normalized],
    ];

    final bundledPaths = paths
        .where(
          (path) => ResourcePackStore.instance.localPathForAsset(path) == null,
        )
        .toList(growable: false);
    try {
      if (bundledPaths.isNotEmpty) {
        await AudioCache.instance.loadAll(bundledPaths);
      }
    } catch (e) {
      debugPrint('[SoundService] AudioCache loadAll ($normalized) warning: $e');
    }

    for (final sfx in Sfx.values) {
      if (_players[sfx] != null && _players[sfx]!.isNotEmpty) {
        continue;
      }
      final count = (sfx == Sfx.wheelTick1 ||
              sfx == Sfx.wheelTick2 ||
              sfx == Sfx.wheelTick3 ||
              sfx == Sfx.diceRoll ||
              sfx == Sfx.diceLand ||
              sfx == Sfx.capsuleCrank ||
              sfx == Sfx.capsuleDrop ||
              sfx == Sfx.envelopeShuffle ||
              sfx == Sfx.envelopeOpen ||
              sfx == Sfx.coinFlip ||
              sfx == Sfx.coinLand ||
              sfx == Sfx.uiTap)
          ? 2
          : 1;
      final list = <_DedicatedPlayer>[];
      for (int i = 0; i < count; i++) {
        final id = 'pj_${normalized}_${sfx.name}_$i';
        final ap = AudioPlayer(playerId: id);
        try {
          await ap.setPlayerMode(PlayerMode.lowLatency);
          await ap.setAudioContext(_audioContext);
          await ap.setReleaseMode(ReleaseMode.stop);
          await ap.setSource(audioSourceForAsset(sfx.assetPathForPack(normalized)));
        } catch (e) {
          debugPrint('[SoundService] Error setting up player $id: $e');
        }
        list.add(_DedicatedPlayer(id: id, sfx: sfx, player: ap));
      }
      _players[sfx] = list;
      _playerIndices[sfx] = 0;
    }

    _loadedSoundPack = normalized;
  }

  Future<void> _disposeSfxPlayers() async {
    for (final list in _players.values) {
      for (final dp in list) {
        dp.autoStopTimer?.cancel();
        dp.player.dispose().catchError((_) {});
      }
    }
    _players.clear();
    _playerIndices.clear();
    _loadedSoundPack = null;
  }

  /// Durasi aman tiap SFX untuk auto-reset status player di Android SoundPool
  Duration _getSfxDuration(Sfx sfx) {
    switch (sfx) {
      case Sfx.wheelTick1:
      case Sfx.wheelTick2:
      case Sfx.wheelTick3:
        return const Duration(milliseconds: 90);
      case Sfx.uiTap:
        return const Duration(milliseconds: 140);
      case Sfx.coinFlip:
        return const Duration(milliseconds: 250);
      case Sfx.coinLand:
        return const Duration(milliseconds: 320);
      case Sfx.diceRoll:
        return const Duration(milliseconds: 380);
      case Sfx.diceLand:
        return const Duration(milliseconds: 450);
      case Sfx.coinHalve:
        return const Duration(milliseconds: 650);
      case Sfx.coinDouble:
      case Sfx.coinRecord:
        return const Duration(milliseconds: 950);
      case Sfx.notifWarning:
        return const Duration(milliseconds: 1000);
      case Sfx.capsuleDrop:
      case Sfx.notifReminder:
        return const Duration(milliseconds: 1200);
      case Sfx.capsuleOpen:
      case Sfx.envelopeShuffle:
      case Sfx.envelopeOpen:
        return const Duration(milliseconds: 1400);
      case Sfx.overBudget:
      case Sfx.wheelLand:
        return const Duration(milliseconds: 1600);
      case Sfx.capsuleCrank:
        return const Duration(milliseconds: 1750);
      case Sfx.winLolos:
        return const Duration(milliseconds: 2500);
      case Sfx.splashJingle:
        return const Duration(milliseconds: 4200);
      case Sfx.wheelSpin:
        return const Duration(milliseconds: 6200);
    }
  }

  /// Mainkan efek suara bersama haptic feedback seketika pada frame yang sama
  void play(
    Sfx sfx, {
    double volume = 1.0,
    double pitch = 1.0,
    bool haptic = true,
  }) {
    // 1. Haptic feedback instan pada frame pemanggilan
    if (haptic && isVibrationEnabled) {
      _triggerHaptic(sfx);
    }

    // 2. Play audio jika suara aktif
    if (!isSoundEnabled) {
      return;
    }

    // 3. Duck musik latar ke 40% selama 1,5 detik saat suara hasil berbunyi
    if (sfx == Sfx.winLolos || sfx == Sfx.overBudget) {
      _duckBgmForEffect();
    }

    final list = _players[sfx];
    if (list == null || list.isEmpty) {
      // Jika belum diinisialisasi (misal di headless unit test), lewati tanpa blokir
      if (!_initialized) {
        return;
      }
      _playFallback(sfx, volume, pitch);
      return;
    }

    final currentIndex = _playerIndices[sfx] ?? 0;
    _playerIndices[sfx] = (currentIndex + 1) % list.length;
    final dedicated = list[currentIndex];

    final effectiveVolume = (volume * masterVolume).clamp(0.0, 1.0);
    final duration = _getSfxDuration(sfx);

    // Batalkan timer auto-stop sebelumnya
    dedicated.autoStopTimer?.cancel();

    _executePlay(
      dedicated: dedicated,
      volume: effectiveVolume,
      pitch: pitch,
      duration: duration,
    );
  }

  Future<void> _executePlay({
    required _DedicatedPlayer dedicated,
    required double volume,
    required double pitch,
    required Duration duration,
  }) async {
    final player = dedicated.player;
    try {
      // Selalu stop dahulu agar streamId native Android di SoundPoolPlayer di-reset ke null.
      // ReleaseMode.stop menjamin audio TIDAK pernah di-unload dari RAM SoundPool.
      await player.stop().catchError((_) {});
      dedicated.isPlaying = false;

      if ((volume - 1.0).abs() > 0.05) {
        await player.setVolume(volume).catchError((_) {});
      }
      if ((pitch - 1.0).abs() > 0.01) {
        await player.setPlaybackRate(pitch).catchError((_) {});
      }

      // Mainkan seketika dari RAM SoundPool (streamId null memicu soundPool.play(soundId) dengan latensi < 1ms)
      await player.resume();
      dedicated.isPlaying = true;

      // Auto-stop setelah selesai agar stream native Android tertutup
      dedicated.autoStopTimer = Timer(duration, () {
        player.stop().catchError((_) {});
        dedicated.isPlaying = false;
      });
    } catch (_) {
      // Fallback jika player native belum di-set sourcenya
      try {
        await player.setReleaseMode(ReleaseMode.stop);
        await player.play(
          audioSourceForAsset(dedicated.sfx.assetPathForPack(_activeSoundPack)),
          volume: volume,
          mode: PlayerMode.lowLatency,
        );
        dedicated.isPlaying = true;
        dedicated.autoStopTimer = Timer(duration, () {
          player.stop().catchError((_) {});
          dedicated.isPlaying = false;
        });
      } catch (e) {
        debugPrint('[SoundService] Play error (${dedicated.sfx.name}): $e');
      }
    }
  }

  Future<void> _playFallback(Sfx sfx, double volume, double pitch) async {
    try {
      final p = _createPlayerInstance('pj_fallback_${sfx.name}');
      final effectiveVolume = (volume * masterVolume).clamp(0.0, 1.0);
      await p.play(
        audioSourceForAsset(sfx.assetPathForPack(_activeSoundPack)),
        volume: effectiveVolume,
        mode: PlayerMode.lowLatency,
      );
      Timer(_getSfxDuration(sfx), () {
        p.dispose().catchError((_) {});
      });
    } catch (e) {
      debugPrint('[SoundService] Fallback error (${sfx.name}): $e');
    }
  }

  /// Mainkan tick roda putar tanpa pengulangan suara yang sama berturut-turut
  /// Pitch ±5% dan volume 0.7 - 1.0 bervariasi sesuai kecepatan
  void playWheelTick({double speed = 1.0}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    // Throttle 60ms untuk melindungi hardware audio buffer
    if (now - _lastTickTime < 60) return;
    _lastTickTime = now;

    // Pilih secara acak antara 1, 2, 3 tanpa ulang berturut-turut
    final availableIndices = [1, 2, 3]..remove(_lastTickIndex);
    final chosenIndex = availableIndices[_rng.nextInt(availableIndices.length)];
    _lastTickIndex = chosenIndex;

    final sfx = chosenIndex == 1
        ? Sfx.wheelTick1
        : (chosenIndex == 2 ? Sfx.wheelTick2 : Sfx.wheelTick3);

    // Variasi pitch ±5% menurut kecepatan
    final pitch = (0.95 + (speed.clamp(0.0, 1.0) * 0.1));
    final volume = (0.7 + (speed.clamp(0.0, 1.0) * 0.3));

    play(sfx, volume: volume, pitch: pitch, haptic: true);
  }

  /// Helper kompatibilitas untuk wheel screen
  void playTick({double speed = 1.0}) {
    playWheelTick(speed: speed);
  }

  /// Helper kompatibilitas untuk menang / lolos
  void playWin() {
    play(Sfx.winLolos, volume: 1.0);
  }

  /// Trigger haptic feedback yang sesuai untuk tiap aksi permainan
  void _triggerHaptic(Sfx sfx) {
    switch (sfx) {
      case Sfx.wheelTick1:
      case Sfx.wheelTick2:
      case Sfx.wheelTick3:
      case Sfx.uiTap:
      case Sfx.coinFlip:
        HapticFeedback.selectionClick();
        break;
      case Sfx.wheelLand:
      case Sfx.winLolos:
      case Sfx.coinLand:
      case Sfx.coinDouble:
        HapticFeedback.mediumImpact();
        break;
      case Sfx.overBudget:
      case Sfx.notifWarning:
        HapticFeedback.heavyImpact();
        break;
      case Sfx.diceRoll:
      case Sfx.capsuleCrank:
      case Sfx.envelopeShuffle:
      case Sfx.coinHalve:
        HapticFeedback.lightImpact();
        break;
      case Sfx.diceLand:
      case Sfx.capsuleDrop:
      case Sfx.capsuleOpen:
      case Sfx.envelopeOpen:
      case Sfx.coinRecord:
        HapticFeedback.mediumImpact();
        break;
      case Sfx.splashJingle:
      case Sfx.wheelSpin:
      case Sfx.notifReminder:
        break;
    }
  }

  /// Ubah status mute (toggle)
  Future<void> toggleMute() async {
    await setSoundEnabled(!isSoundEnabled);
  }

  /// Ubah pengaturan suara aktif/nonaktif
  Future<void> setSoundEnabled(bool enabled) async {
    settingsNotifier.value = settings.copyWith(soundEnabled: enabled);
    isMutedNotifier.value = !enabled;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keySound, enabled);
    } catch (_) {}
    if (!enabled) {
      _stopBgm(immediate: true);
    } else {
      await _maybeStartBgm();
    }
  }

  /// Ubah pengaturan getaran aktif/nonaktif
  Future<void> setVibrationEnabled(bool enabled) async {
    settingsNotifier.value = settings.copyWith(vibrationEnabled: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyVibration, enabled);
    } catch (_) {}
  }

  /// Ubah volume master (0.0 sampai 1.0)
  Future<void> setVolume(double newVolume) async {
    final clamped = newVolume.clamp(0.0, 1.0).toDouble();
    settingsNotifier.value = settings.copyWith(volume: clamped);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_keyVolume, clamped);
    } catch (_) {}
    if (_bgmActive) {
      _bgmFadeTimer?.cancel();
      _bgmFadeTimer = null;
      _applyBgmVolume(_desiredBgmVolume);
    }
  }

  /// Mengubah sakelar "Musik latar" (default mati) dan menyimpannya per pengguna.
  Future<void> setBgmEnabled(bool enabled) async {
    settingsNotifier.value = settings.copyWith(bgmEnabled: enabled);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(bgmEnabledPrefsKey, enabled);
    } catch (_) {}
    if (!enabled) {
      _stopBgm(immediate: true);
    } else {
      await _maybeStartBgm();
    }
  }

  /// Menandai splash selesai sehingga musik latar boleh mulai (aturan BGM 1).
  void onSplashCompleted() {
    if (_splashCompleted) {
      unawaited(_maybeStartBgm());
      return;
    }
    _splashCompleted = true;
    unawaited(_maybeStartBgm());
  }

  /// Menangani daur hidup aplikasi: musik latar berhenti saat aplikasi ke latar
  /// (termasuk saat panggilan masuk) dan mulai lagi saat kembali ke depan.
  void handleAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _appInForeground = true;
        unawaited(_maybeStartBgm());
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _appInForeground = false;
        _stopBgm(immediate: true);
        break;
    }
  }

  /// Memeriksa apakah ada media lain yang sedang diputar lewat platform channel
  /// `AudioManager.isMusicActive` (fallback `false` bila channel tidak tersedia).
  Future<bool> isExternalMusicActive() async {
    final override = externalMusicActiveChecker;
    if (override != null) {
      try {
        return await override();
      } catch (_) {
        return false;
      }
    }
    try {
      final active =
          await _audioManagerChannel.invokeMethod<bool>('isMusicActive');
      return active ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }

  Future<void> _maybeStartBgm() async {
    if (!canPlayBgm) {
      if (_bgmActive) _stopBgm(immediate: true);
      return;
    }
    if (_bgmActive) {
      _applyBgmVolume(_desiredBgmVolume);
      return;
    }

    final epoch = _bgmEpoch;
    final externalActive = await isExternalMusicActive();
    if (epoch != _bgmEpoch || !canPlayBgm || _bgmActive) return;
    if (externalActive) return;

    _bgmActive = true;
    _bgmDucked = false;
    bgmStartCount++;
    _bgmCurrentVolume = 0.0;
    final relPath = Sfx.bgm.assetPathForPack(_activeSoundPack);
    final player = _ensureBgmPlayer();

    try {
      await player.play(relPath, volume: 0.0);
    } catch (e) {
      debugPrint('[SoundService] BGM play warning: $e');
    }

    if (epoch != _bgmEpoch || !canPlayBgm || !_bgmActive) {
      if (_bgmActive && !canPlayBgm) {
        _stopBgm(immediate: true);
      }
      return;
    }
    _startBgmFade(to: bgmTargetVolume, duration: bgmFadeDuration);
  }

  BgmPlayerHandle _ensureBgmPlayer() {
    if (_bgmPlayer == null) {
      final factory = bgmPlayerFactoryForTest ?? _AudioPlayerBgmHandle.new;
      _bgmPlayer = factory();
      bgmPlayerInstanceCount++;
    }
    return _bgmPlayer!;
  }

  double get _desiredBgmVolume {
    final target = bgmTargetVolume;
    return _bgmDucked ? target * bgmDuckRatio : target;
  }

  void _applyBgmVolume(double volume) {
    final clamped = volume.clamp(0.0, 1.0).toDouble();
    _bgmCurrentVolume = clamped;
    final player = _bgmPlayer;
    if (player != null) {
      try {
        player.setVolume(clamped).catchError((_) {});
      } catch (_) {}
    }
  }

  void _startBgmFade({required double to, required Duration duration}) {
    _bgmFadeTimer?.cancel();
    _bgmFadeTimer = null;
    final from = _bgmCurrentVolume;
    if (duration <= Duration.zero || (to - from).abs() < 0.0001) {
      _applyBgmVolume(to);
      return;
    }
    const stepMs = 50;
    final totalMs = duration.inMilliseconds;
    final steps = math.max(1, (totalMs / stepMs).ceil());
    final interval = Duration(milliseconds: (totalMs / steps).round());
    var step = 0;
    _bgmFadeTimer = Timer.periodic(interval, (timer) {
      step++;
      final t = step / steps;
      _applyBgmVolume(from + (to - from) * t);
      if (step >= steps) {
        timer.cancel();
        _bgmFadeTimer = null;
      }
    });
  }

  void _stopBgm({bool immediate = true}) {
    _bgmEpoch++;
    _bgmFadeTimer?.cancel();
    _bgmFadeTimer = null;
    _bgmDuckTimer?.cancel();
    _bgmDuckTimer = null;
    final wasActive = _bgmActive;
    _bgmActive = false;
    _bgmDucked = false;
    _bgmCurrentVolume = 0.0;
    if (wasActive) bgmStopCount++;
    final player = _bgmPlayer;
    if (player != null) {
      try {
        player.stop().catchError((_) {});
      } catch (_) {}
      try {
        player.setVolume(0.0).catchError((_) {});
      } catch (_) {}
    }
  }

  void _duckBgmForEffect() {
    if (!_bgmActive) return;
    bgmDuckCount++;
    _bgmDucked = true;
    _bgmFadeTimer?.cancel();
    _bgmFadeTimer = null;
    _applyBgmVolume(bgmTargetVolume * bgmDuckRatio);
    _bgmDuckTimer?.cancel();
    _bgmDuckTimer = Timer(bgmDuckDuration, () {
      _bgmDuckTimer = null;
      if (!_bgmActive) return;
      _bgmDucked = false;
      _applyBgmVolume(bgmTargetVolume);
    });
  }

  /// Mengatur ulang seluruh status BGM (khusus unit test).
  @visibleForTesting
  void resetBgmStateForTest() {
    _bgmEpoch++;
    _bgmFadeTimer?.cancel();
    _bgmFadeTimer = null;
    _bgmDuckTimer?.cancel();
    _bgmDuckTimer = null;
    _bgmPlayer?.dispose().catchError((_) {});
    _bgmPlayer = null;
    bgmPlayerFactoryForTest = null;
    _bgmActive = false;
    _bgmDucked = false;
    _bgmCurrentVolume = 0.0;
    _splashCompleted = false;
    _appInForeground = true;
    bgmStartCount = 0;
    bgmStopCount = 0;
    bgmDuckCount = 0;
    bgmPlayerInstanceCount = 0;
    externalMusicActiveChecker = null;
  }

  /// Penyedia waktu untuk kalkulasi throttle agar pengujian di `FakeAsync` deterministik.
  @visibleForTesting
  DateTime Function() clockNowProvider = DateTime.now;

  DateTime _resolveNow(DateTime? explicitNow) => explicitNow ?? clockNowProvider();

  /// Memutar suara meong lembut saat maskot Mochi diketuk, di-throttle 600ms
  /// agar ketukan cepat tidak memicu spam audio. Mengembalikan `true` bila dipicu.
  bool playMeow({
    DateTime? now,
    double volume = 0.85,
    bool haptic = true,
  }) {
    final timestamp = _resolveNow(now);
    if (_lastMeowAt != null &&
        timestamp.difference(_lastMeowAt!) < meowThrottle) {
      return false;
    }
    _lastMeowAt = timestamp;
    meowTriggerCount++;

    if (haptic && isVibrationEnabled) {
      try {
        HapticFeedback.lightImpact().catchError((_) {});
      } catch (_) {}
    }

    if (!isSoundEnabled || !_initialized) {
      return true;
    }

    _playMeowAssetOrFallback(volume);
    return true;
  }

  /// Mengatur ulang pengunci throttle meong (khusus unit test).
  @visibleForTesting
  void resetMeowThrottle() {
    _lastMeowAt = null;
    meowTriggerCount = 0;
    furinTriggerCount = 0;
    gongTriggerCount = 0;
    _lastMascotSoundAsset = null;
    clockNowProvider = DateTime.now;
  }

  void _triggerMascotTapHaptic(bool haptic) {
    if (haptic && isVibrationEnabled) {
      try {
        HapticFeedback.lightImpact().catchError((_) {});
      } catch (_) {}
    }
  }

  /// Memutar umpan balik suara saat pengguna mengetuk maskot tema.
  /// Mochi memutar meong acak, tema ber-suara-pelengkap memutar file khusus
  /// paketnya (furin/bell/ombak/powerup/gong_ageng/burung/mangkuk/gong),
  /// sedangkan tema tanpa pelengkap memutar [Sfx.uiTap]. Semua dibatasi satu
  /// suara per 600ms agar tidak memicu spam audio.
  bool playMascotTap(
    PutarTheme theme, {
    DateTime? now,
    double volume = 1.0,
    bool haptic = true,
  }) {
    if (theme.mascot == null) return false;
    if (theme.mascot == PutarMascotKind.mochi) {
      final triggered = playMeow(now: now, volume: volume, haptic: haptic);
      if (triggered) {
        _lastMascotSoundAsset = 'audio/kucing/meow.wav';
      }
      return triggered;
    }

    final timestamp = _resolveNow(now);
    if (_lastMeowAt != null &&
        timestamp.difference(_lastMeowAt!).abs() < meowThrottle) {
      return false;
    }
    _lastMeowAt = timestamp;
    meowTriggerCount += 1;

    final packId = normalizeSoundPackId(theme.soundPackId);
    final extraAsset = mascotTapAssetForPack(packId);
    if (extraAsset != null) {
      _lastMascotSoundAsset = extraAsset;
      if (extraAsset.endsWith('/furin.wav')) furinTriggerCount += 1;
      if (extraAsset.endsWith('/gong.wav')) gongTriggerCount += 1;
      _triggerMascotTapHaptic(haptic);
      if (!isSoundEnabled || !_initialized) {
        return true;
      }
      unawaited(_playMascotExtraAsset(extraAsset, volume: volume));
      return true;
    }

    _lastMascotSoundAsset = Sfx.uiTap.assetPathForPack(_activeSoundPack);
    play(Sfx.uiTap, volume: volume, haptic: haptic);
    return true;
  }

  /// Memutar suara dengkuran (purr) halus saat Mochi ditahan agak lama (~1 detik).
  /// Di-throttle 800ms agar tidak memicu spam audio.
  bool playPurr({
    DateTime? now,
    double volume = 0.85,
    bool haptic = true,
  }) {
    final timestamp = _resolveNow(now);
    if (_lastPurrAt != null &&
        timestamp.difference(_lastPurrAt!) < purrThrottle) {
      return false;
    }
    _lastPurrAt = timestamp;
    purrTriggerCount++;

    if (haptic && isVibrationEnabled) {
      try {
        HapticFeedback.mediumImpact().catchError((_) {});
      } catch (_) {}
    }

    if (!isSoundEnabled || !_initialized) {
      return true;
    }

    _playPurrAsset(volume);
    return true;
  }

  /// Mengatur ulang pengunci throttle dengkuran (khusus unit test).
  @visibleForTesting
  void resetPurrThrottle() {
    _lastPurrAt = null;
    purrTriggerCount = 0;
  }

  Future<bool> _isAudioAssetAvailable(String relAssetPath) async {
    final localPath = ResourcePackStore.instance.localPathForAsset(relAssetPath);
    if (localPath != null) {
      try {
        return File(localPath).existsSync();
      } catch (_) {
        return false;
      }
    }
    try {
      await rootBundle.load('assets/$relAssetPath');
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _playMeowAssetOrFallback(double volume) async {
    final variant = _rng.nextInt(3) + 1;
    final relPath = 'audio/kucing/meow_$variant.wav';
    if (!await _isAudioAssetAvailable(relPath)) {
      play(
        Sfx.uiTap,
        volume: volume * 0.85,
        pitch: 1.35,
        haptic: false,
      );
      return;
    }
    try {
      final p = _meowPlayer ??= _createPlayerInstance('pj_meow');
      final effectiveVolume = (volume * masterVolume).clamp(0.0, 1.0);
      await p.stop().catchError((_) {});
      await p.play(
        audioSourceForAsset(relPath),
        volume: effectiveVolume,
        mode: PlayerMode.lowLatency,
      );
    } catch (_) {
      play(
        Sfx.uiTap,
        volume: volume * 0.85,
        pitch: 1.35,
        haptic: false,
      );
    }
  }

  Future<void> _playMascotExtraAsset(
    String relPath, {
    required double volume,
  }) async {
    if (!await _isAudioAssetAvailable(relPath)) {
      debugPrint('[SoundService] playMascotExtraAsset missing ($relPath)');
      play(
        Sfx.uiTap,
        volume: volume * 0.85,
        pitch: 1.35,
        haptic: false,
      );
      return;
    }
    try {
      final p = _mascotExtraPlayer ??= _createPlayerInstance('pj_mascot_extra');
      final effectiveVolume = (volume * masterVolume).clamp(0.0, 1.0);
      await p.stop().catchError((_) {});
      await p.play(
        audioSourceForAsset(relPath),
        volume: effectiveVolume,
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      debugPrint('[SoundService] playMascotExtraAsset fallback ($relPath): $e');
      play(
        Sfx.uiTap,
        volume: volume * 0.85,
        pitch: 1.35,
        haptic: false,
      );
    }
  }

  Future<void> _playPurrAsset(double volume) async {
    const relPath = 'audio/kucing/purr.wav';
    if (!await _isAudioAssetAvailable(relPath)) return;
    try {
      final p = _purrPlayer ??= _createPlayerInstance('pj_purr');
      final effectiveVolume = (volume * masterVolume).clamp(0.0, 1.0);
      await p.stop().catchError((_) {});
      await p.play(
        audioSourceForAsset(relPath),
        volume: effectiveVolume,
        mode: PlayerMode.lowLatency,
      );
    } catch (e) {
      debugPrint('[SoundService] playPurr fallback: $e');
    }
  }

  void dispose() {
    _bgmEpoch++;
    _bgmFadeTimer?.cancel();
    _bgmFadeTimer = null;
    _bgmDuckTimer?.cancel();
    _bgmDuckTimer = null;
    _bgmActive = false;
    _bgmDucked = false;
    _bgmCurrentVolume = 0.0;
    _bgmPlayer?.dispose().catchError((_) {});
    _bgmPlayer = null;
    _splashMediaPlayer?.dispose().catchError((_) {});
    _splashMediaPlayer = null;
    _meowPlayer?.dispose().catchError((_) {});
    _meowPlayer = null;
    _purrPlayer?.dispose().catchError((_) {});
    _purrPlayer = null;
    _mascotExtraPlayer?.dispose().catchError((_) {});
    _mascotExtraPlayer = null;
    _disposeSfxPlayers();
    _initialized = false;
    _initFuture = null;
  }
}

/// StateNotifier untuk integrasi reaktif dengan Riverpod
class SoundSettingsNotifier extends StateNotifier<SoundSettings> {
  SoundSettingsNotifier() : super(SoundService.instance.settings) {
    SoundService.instance.settingsNotifier.addListener(_sync);
  }

  void _sync() {
    state = SoundService.instance.settings;
  }

  Future<void> setSoundEnabled(bool enabled) =>
      SoundService.instance.setSoundEnabled(enabled);

  Future<void> setVibrationEnabled(bool enabled) =>
      SoundService.instance.setVibrationEnabled(enabled);

  Future<void> setVolume(double volume) =>
      SoundService.instance.setVolume(volume);

  Future<void> setBgmEnabled(bool enabled) =>
      SoundService.instance.setBgmEnabled(enabled);

  Future<void> toggleMute() =>
      SoundService.instance.toggleMute();

  @override
  void dispose() {
    SoundService.instance.settingsNotifier.removeListener(_sync);
    super.dispose();
  }
}

/// Riverpod Providers
final soundServiceProvider = Provider<SoundService>((ref) {
  return SoundService.instance;
});

final soundSettingsProvider =
    StateNotifierProvider<SoundSettingsNotifier, SoundSettings>((ref) {
  return SoundSettingsNotifier();
});
