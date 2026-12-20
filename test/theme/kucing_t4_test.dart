import 'dart:io';
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:putar_jajan/core/group/services/group_auth_service.dart';
import 'package:putar_jajan/core/group/widgets/in_app_banner.dart';
import 'package:putar_jajan/core/painters/mochi_painter.dart';
import 'package:putar_jajan/core/theme/app_theme.dart';
import 'package:putar_jajan/core/theme/theme_controller.dart';
import 'package:putar_jajan/core/utils/sound_service.dart';
import 'package:putar_jajan/core/widgets/sticker_card.dart';
import 'package:putar_jajan/features/notifications/notification_service.dart';

class _WavInfo {
  const _WavInfo({
    required this.sampleRate,
    required this.channels,
    required this.bitsPerSample,
    required this.frames,
    required this.firstSample,
    required this.lastSample,
  });

  final int sampleRate;
  final int channels;
  final int bitsPerSample;
  final int frames;
  final int firstSample;
  final int lastSample;

  double get durationSeconds => frames / sampleRate;
}

class _FakeBgmHandle implements BgmPlayerHandle {
  final List<String> playedAssets = [];
  final List<double> volumes = [];
  int stopCount = 0;
  int disposeCount = 0;
  bool disposed = false;

  @override
  Future<void> play(String assetPath, {required double volume}) async {
    playedAssets.add(assetPath);
    volumes.add(volume);
  }

  @override
  Future<void> setVolume(double volume) async {
    volumes.add(volume);
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> dispose() async {
    disposeCount++;
    disposed = true;
  }
}

_WavInfo _readWavInfo(String path) {
  final bytes = File(path).readAsBytesSync();
  final data = ByteData.sublistView(bytes);
  expect(String.fromCharCodes(bytes.sublist(0, 4)), equals('RIFF'),
      reason: path);
  expect(String.fromCharCodes(bytes.sublist(8, 12)), equals('WAVE'),
      reason: path);

  int offset = 12;
  int? sampleRate;
  int? channels;
  int? bits;
  int? dataOffset;
  int? dataSize;
  while (offset + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final size = data.getUint32(offset + 4, Endian.little);
    if (id == 'fmt ') {
      channels = data.getUint16(offset + 10, Endian.little);
      sampleRate = data.getUint32(offset + 12, Endian.little);
      bits = data.getUint16(offset + 22, Endian.little);
    } else if (id == 'data') {
      dataOffset = offset + 8;
      dataSize = size;
      break;
    }
    offset += 8 + size + (size.isOdd ? 1 : 0);
  }

  expect(sampleRate, isNotNull, reason: 'fmt chunk hilang: $path');
  expect(channels, isNotNull, reason: 'fmt chunk hilang: $path');
  expect(bits, equals(16), reason: 'WAV harus PCM 16-bit: $path');
  expect(dataOffset, isNotNull, reason: 'data chunk hilang: $path');

  final bytesPerSample = bits! ~/ 8;
  final frameBytes = bytesPerSample * channels!;
  final frames = dataSize! ~/ frameBytes;
  expect(frames, greaterThan(0), reason: path);
  final start = dataOffset!;
  final firstSample = data.getInt16(start, Endian.little);
  final lastSample =
      data.getInt16(start + (frames - 1) * frameBytes, Endian.little);

  return _WavInfo(
    sampleRate: sampleRate!,
    channels: channels,
    bitsPerSample: bits,
    frames: frames,
    firstSample: firstSample,
    lastSample: lastSample,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const notifChannel = MethodChannel('dexterous.com/flutter/local_notifications');
  const tzChannel = MethodChannel('flutter_timezone');

  final List<MethodCall> recordedNotifCalls = [];

  setUp(() async {
    recordedNotifCalls.clear();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    SharedPreferences.setMockInitialValues({
      'pj_friday_reminder_enabled': true,
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, (MethodCall call) async {
      recordedNotifCalls.add(call);
      switch (call.method) {
        case 'initialize':
          return true;
        case 'createNotificationChannel':
          return null;
        case 'canScheduleExactNotifications':
          return true;
        case 'cancel':
        case 'zonedSchedule':
        case 'show':
          return true;
        default:
          return null;
      }
    });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tzChannel, (MethodCall call) async {
      if (call.method == 'getLocalTimezone') {
        return 'Asia/Jakarta';
      }
      return null;
    });

    NotificationService.instance.resetThemeForTest();
    await SoundService.instance.setSoundPack(SoundService.defaultSoundPackId);
    SoundService.instance.resetPurrThrottle();
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tzChannel, null);
    NotificationService.instance.resetThemeForTest();
    await SoundService.instance.setSoundPack(SoundService.defaultSoundPackId);
    SoundService.instance.resetPurrThrottle();
  });

  group('T4: Aset Paket Audio & Sumber Daya Android', () {
    test('Paket Pasar Malam & Kucing memiliki seluruh 23 SFX resmi + aset ekstra', () {
      for (final sfx in Sfx.values) {
        final pmFile = File('assets/${sfx.assetPathForPack('pasar_malam')}');
        final ktFile = File('assets/${sfx.assetPathForPack('kucing')}');
        expect(
          pmFile.existsSync(),
          isTrue,
          reason: 'Hilang di pasar_malam: ${pmFile.path}',
        );
        expect(
          pmFile.lengthSync(),
          greaterThan(0),
          reason: 'Kosong di pasar_malam: ${pmFile.path}',
        );
        expect(
          ktFile.existsSync(),
          isTrue,
          reason: 'Hilang di kucing: ${ktFile.path}',
        );
        expect(
          ktFile.lengthSync(),
          greaterThan(0),
          reason: 'Kosong di kucing: ${ktFile.path}',
        );
      }

      for (final extra in const [
        'meow_1.wav',
        'meow_2.wav',
        'meow_3.wav',
        'purr.wav',
        'bgm.wav',
      ]) {
        final file = File('assets/audio/kucing/$extra');
        expect(file.existsSync(), isTrue, reason: 'Hilang ekstra: ${file.path}');
        expect(file.lengthSync(), greaterThan(0));
      }
    });

    test('Semua paket tema lengkap: 23 SFX + pelengkap + bgm.wav 32 detik mulus', () {
      const extrasByPack = <String, List<String>>{
        'pasar_malam': ['bgm.wav'],
        'kucing': ['meow_1.wav', 'meow_2.wav', 'meow_3.wav', 'purr.wav', 'bgm.wav'],
        'warung_senja': ['bell.wav', 'bgm.wav'],
        'pantai_santai': ['ombak.wav', 'bgm.wav'],
        'arcade_retro': ['powerup.wav', 'bgm.wav'],
        'batik_sogan': ['gong_ageng.wav', 'bgm.wav'],
        'sawah_teduh': ['burung.wav', 'bgm.wav'],
        'langit_candi': ['mangkuk.wav', 'bgm.wav'],
        'sakura': ['furin.wav', 'bgm.wav'],
        'samurai': ['gong.wav', 'bgm.wav'],
      };
      expect(Sfx.values.length, equals(23));
      for (final entry in extrasByPack.entries) {
        final pack = entry.key;
        for (final sfx in Sfx.values) {
          final file = File('assets/${sfx.assetPathForPack(pack)}');
          expect(file.existsSync(), isTrue,
              reason: 'Hilang di $pack: ${file.path}');
          expect(file.lengthSync(), greaterThan(0), reason: 'Kosong di $pack: ${file.path}');
        }
        for (final name in entry.value) {
          final file = File('assets/audio/$pack/$name');
          expect(file.existsSync(), isTrue, reason: 'Hilang ekstra: ${file.path}');
          expect(file.lengthSync(), greaterThan(0), reason: 'Kosong ekstra: ${file.path}');
        }
        expect(
          SoundService.extraAssetsForPack(pack),
          equals(entry.value.map((n) => 'audio/$pack/$n').toList()),
          reason: pack,
        );
        expect(SoundService.packHasBgm(pack), isTrue, reason: pack);
        expect(Sfx.bgm.assetPathForPack(pack), equals('audio/$pack/bgm.wav'));
        expect(Sfx.bgm.hasForPack(pack), isTrue, reason: pack);

        final info = _readWavInfo('assets/audio/$pack/bgm.wav');
        expect(info.sampleRate, equals(44100), reason: pack);
        expect(info.channels, equals(1), reason: pack);
        expect(info.bitsPerSample, equals(16), reason: pack);
        expect(info.durationSeconds, closeTo(32.0, 0.001), reason: pack);
        // Loop tanpa klik: sampel awal & akhir berada dekat titik nol.
        expect(info.firstSample.abs(), lessThanOrEqualTo(2048), reason: pack);
        expect(info.lastSample.abs(), lessThanOrEqualTo(2048), reason: pack);
      }

      for (final id in extrasByPack.keys) {
        expect(SoundService.normalizeSoundPackId(id), equals(id));
      }
      expect(Sfx.bgm.assetPath, equals('audio/bgm.wav'));
      expect(SoundService.hasMascotTapSound('kucing'), isTrue);
      expect(SoundService.hasMascotTapSound('warung_senja'), isTrue);
      expect(SoundService.mascotTapAssetForPack('pantai_santai'), equals('audio/pantai_santai/ombak.wav'));
      expect(SoundService.mascotTapAssetForPack('arcade_retro'), equals('audio/arcade_retro/powerup.wav'));
      expect(SoundService.mascotTapAssetForPack('batik_sogan'), equals('audio/batik_sogan/gong_ageng.wav'));
      expect(SoundService.mascotTapAssetForPack('sawah_teduh'), equals('audio/sawah_teduh/burung.wav'));
      expect(SoundService.mascotTapAssetForPack('langit_candi'), equals('audio/langit_candi/mangkuk.wav'));
      expect(SoundService.mascotTapAssetForPack('sakura'), equals('audio/sakura/furin.wav'));
      expect(SoundService.mascotTapAssetForPack('samurai'), equals('audio/samurai/gong.wav'));

      final furin = _readWavInfo('assets/audio/sakura/furin.wav');
      final gong = _readWavInfo('assets/audio/samurai/gong.wav');
      expect(furin.durationSeconds, greaterThan(1.0));
      expect(gong.durationSeconds, greaterThan(1.0));
    });

    test('Android res/raw suara notifikasi & seluruh ikon status bar 10 tema tersedia', () {
      for (final rawFile in const [
        'android/app/src/main/res/raw/notif_warning.wav',
        'android/app/src/main/res/raw/notif_reminder.wav',
        'android/app/src/main/res/raw/notif_warning_kucing.wav',
        'android/app/src/main/res/raw/notif_reminder_kucing.wav',
        'android/app/src/main/res/raw/notif_warning_sakura.wav',
        'android/app/src/main/res/raw/notif_reminder_sakura.wav',
        'android/app/src/main/res/raw/notif_warning_samurai.wav',
        'android/app/src/main/res/raw/notif_reminder_samurai.wav',
      ]) {
        final file = File(rawFile);
        expect(file.existsSync(), isTrue, reason: 'Missing raw: $rawFile');
        expect(file.lengthSync(), greaterThan(0));
      }

      for (final iconPath in const [
        'android/app/src/main/res/drawable/ic_stat_notification_kucing.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_warung_senja.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_pantai_santai.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_arcade_retro.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_batik_sogan.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_sawah_teduh.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_langit_candi.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_sakura_pink.xml',
        'android/app/src/main/res/drawable/ic_stat_notification_samurai_kumo.xml',
      ]) {
        final statIcon = File(iconPath);
        expect(statIcon.existsSync(), isTrue, reason: 'Missing icon: $iconPath');
        final xml = statIcon.readAsStringSync();
        expect(xml.contains('<vector'), isTrue);
        expect(xml.contains('#FFFFFFFF'), isTrue);
      }
    });

    test('Aset launcher Android 5 tema baru lengkap & MainActivity memuat 10 tema', () {
      const specs = <String, (String, String, String)>{
        'batik_sogan': ('BatikSogan', 'bk', '#F3E3C3'),
        'sawah_teduh': ('SawahTeduh', 'sw', '#E9F2DC'),
        'langit_candi': ('LangitCandi', 'lc', '#E8E3F3'),
        'sakura_pink': ('SakuraPink', 'sk', '#FFE8F1'),
        'samurai_kumo': ('SamuraiKumo', 'sm', '#0D0E11'),
      };
      final res = 'android/app/src/main/res';
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();
      final colors = File('$res/values/colors.xml').readAsStringSync();
      final mainKt = File(
        'android/app/src/main/kotlin/com/putarjajan/putar_jajan/MainActivity.kt',
      ).readAsStringSync();

      // Total 10 activity launcher (1 utama + 9 tema) di manifest.
      expect(
        'android.intent.category.LAUNCHER'.allMatches(manifest).length,
        equals(10),
      );

      for (final entry in specs.entries) {
        final id = entry.key;
        final (style, shortId, color) = entry.value;

        final fg = File('$res/drawable/ic_launcher_${id}_foreground.xml');
        expect(fg.existsSync(), isTrue, reason: fg.path);
        final fgXml = fg.readAsStringSync();
        expect(fgXml.contains('android:viewportWidth="108"'), isTrue);
        expect(fgXml.contains('android:translateX="24"'), isTrue);
        expect(fgXml.contains('android:scaleX="0.6"'), isTrue);
        expect(fgXml.contains('android:pathData='), isTrue);

        final mono = File('$res/drawable/ic_launcher_${id}_monochrome.xml');
        expect(mono.existsSync(), isTrue, reason: mono.path);
        final monoXml = mono.readAsStringSync();
        expect(monoXml.contains('android:translateX="25.2"'), isTrue);
        expect(monoXml.contains('android:scaleX="2.4"'), isTrue);
        expect(monoXml.contains('#FF000000'), isTrue);

        final stat = File('$res/drawable/ic_stat_notification_$id.xml');
        expect(stat.existsSync(), isTrue, reason: stat.path);
        expect(stat.readAsStringSync(), contains('#FFFFFFFF'));

        final launchBg = File('$res/drawable/launch_background_$id.xml');
        expect(launchBg.existsSync(), isTrue, reason: launchBg.path);
        final launchXml = launchBg.readAsStringSync();
        expect(launchXml, contains('@color/splash_${id}_background'));
        expect(launchXml, contains('@drawable/ic_launcher_${id}_foreground'));

        final adaptive = File('$res/mipmap-anydpi-v26/ic_launcher_$id.xml');
        final adaptiveRound =
            File('$res/mipmap-anydpi-v26/ic_launcher_${id}_round.xml');
        expect(adaptive.existsSync(), isTrue, reason: adaptive.path);
        expect(adaptiveRound.existsSync(), isTrue, reason: adaptiveRound.path);
        for (final file in [adaptive, adaptiveRound]) {
          final xml = file.readAsStringSync();
          expect(xml, contains('<adaptive-icon'));
          expect(xml, contains('@color/ic_launcher_${id}_background'));
          expect(xml, contains('@drawable/ic_launcher_${id}_foreground'));
          expect(xml, contains('@drawable/ic_launcher_${id}_monochrome'));
        }

        final legacy = File('$res/mipmap-anydpi/ic_launcher_$id.xml');
        final legacyRound =
            File('$res/mipmap-anydpi/ic_launcher_${id}_round.xml');
        expect(legacy.existsSync(), isTrue, reason: legacy.path);
        expect(legacyRound.existsSync(), isTrue, reason: legacyRound.path);
        expect(legacy.readAsStringSync(),
            contains('@drawable/ic_launcher_${id}_foreground'));
        expect(legacyRound.readAsStringSync(), contains('android:shape="oval"'));

        expect(colors, contains('ic_launcher_${id}_background'));
        expect(colors, contains('splash_${id}_background'));
        expect(colors, contains(color));

        for (final stylesPath in [
          '$res/values/styles.xml',
          '$res/values-night/styles.xml',
        ]) {
          final styles = File(stylesPath).readAsStringSync();
          expect(styles, contains('name="LaunchTheme$style"'));
          expect(styles, contains('@drawable/launch_background_$id'));
        }
        for (final stylesPath in [
          '$res/values-v31/styles.xml',
          '$res/values-night-v31/styles.xml',
        ]) {
          final styles = File(stylesPath).readAsStringSync();
          expect(styles, contains('name="LaunchTheme$style"'));
          expect(styles, contains(color));
          expect(styles, contains('@drawable/ic_launcher_${id}_foreground'));
        }

        expect(manifest, contains('.${style}LauncherActivity'));
        expect(manifest, contains('@mipmap/ic_launcher_$id'));
        expect(manifest, contains('@mipmap/ic_launcher_${id}_round'));
        expect(manifest, contains('@style/LaunchTheme$style'));

        final activityFile = File(
          'android/app/src/main/kotlin/com/putarjajan/putar_jajan/${style}LauncherActivity.kt',
        );
        expect(activityFile.existsSync(), isTrue, reason: activityFile.path);
        expect(
          activityFile.readAsStringSync(),
          contains('class ${style}LauncherActivity : MainActivity()'),
        );

        expect(mainKt, contains('componentClass = "com.putarjajan.putar_jajan.${style}LauncherActivity"'));
        expect(mainKt, contains('shortId = "$shortId"'));
        expect(mainKt, contains('R.mipmap.ic_launcher_$id'));
      }

      // Channel audio_manager untuk memeriksa media eksternal (AudioManager.isMusicActive).
      expect(
        mainKt,
        contains('AUDIO_MANAGER_CHANNEL = "com.putarjajan.putar_jajan/audio_manager"'),
      );
      expect(mainKt, contains('"isMusicActive"'));
      expect(mainKt, contains('AUDIO_SERVICE'));
    });
  });

  group('T4: SoundService Paket Suara Per Tema & Purr', () {
    test('Sfx.assetPathForPack dan SoundService.setSoundPack berpindah bersih', () async {
      expect(
        Sfx.splashJingle.assetPathForPack('pasar_malam'),
        equals('audio/pasar_malam/splash_jingle.wav'),
      );
      expect(
        Sfx.splashJingle.assetPathForPack('kucing'),
        equals('audio/kucing/splash_jingle.wav'),
      );
      expect(
        Sfx.splashJingle.assetPathForPack('tidak_dikenal'),
        equals('audio/pasar_malam/splash_jingle.wav'),
      );

      final svc = SoundService.instance;
      expect(svc.activeSoundPack, equals('pasar_malam'));
      expect(svc.resolveAssetPath(Sfx.wheelLand), equals('audio/pasar_malam/wheel_land.wav'));

      await svc.setSoundPack('kucing');
      expect(svc.activeSoundPack, equals('kucing'));
      expect(svc.resolveAssetPath(Sfx.wheelLand), equals('audio/kucing/wheel_land.wav'));

      await svc.setSoundPack('pasar_malam');
      expect(svc.activeSoundPack, equals('pasar_malam'));
      expect(svc.resolveAssetPath(Sfx.wheelLand), equals('audio/pasar_malam/wheel_land.wav'));

      for (final theme in PutarTheme.registeredThemes) {
        await svc.setSoundPack(theme.soundPackId);
        expect(
          svc.activeSoundPack,
          equals(SoundService.normalizeSoundPackId(theme.soundPackId)),
        );
      }
    });

    test('SoundService.playMascotTap mendukung semua maskot tema dengan throttle 600ms', () {
      final svc = SoundService.instance;
      svc.resetMeowThrottle();
      final t0 = DateTime(2026, 11, 14, 18, 0, 0);

      expect(svc.playMascotTap(PutarTheme.pasarMalam, now: t0, haptic: false), isFalse);
      expect(svc.playMascotTap(PutarTheme.warungSenja, now: t0, haptic: false), isTrue);
      expect(svc.meowTriggerCount, equals(1));
      expect(
        svc.playMascotTap(
          PutarTheme.pantaiSantai,
          now: t0.add(const Duration(milliseconds: 599)),
          haptic: false,
        ),
        isFalse,
      );
      expect(
        svc.playMascotTap(
          PutarTheme.arcadeRetro,
          now: t0.add(const Duration(milliseconds: 600)),
          haptic: false,
        ),
        isTrue,
      );
      expect(svc.meowTriggerCount, equals(2));
    });

    test('SoundService.playPurr melakukan throttle ketat 800ms', () {
      final svc = SoundService.instance;
      svc.resetPurrThrottle();
      final t0 = DateTime(2026, 11, 14, 18, 0, 0);

      expect(svc.playPurr(now: t0, haptic: false), isTrue);
      expect(svc.purrTriggerCount, equals(1));

      expect(
        svc.playPurr(now: t0.add(const Duration(milliseconds: 400)), haptic: false),
        isFalse,
      );
      expect(svc.purrTriggerCount, equals(1));

      expect(
        svc.playPurr(now: t0.add(const Duration(milliseconds: 799)), haptic: false),
        isFalse,
      );
      expect(svc.purrTriggerCount, equals(1));

      expect(
        svc.playPurr(now: t0.add(const Duration(milliseconds: 800)), haptic: false),
        isTrue,
      );
      expect(svc.purrTriggerCount, equals(2));
    });

    testWidgets('MochiWidget long-press memicu SoundService.playPurr', (tester) async {
      SoundService.instance.resetPurrThrottle();
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(PutarTheme.kucingManis),
          home: const Scaffold(
            body: Center(
              child: MochiWidget(
                size: 120,
                enableTap: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      await tester.longPress(find.byType(MochiWidget));
      await tester.pump(const Duration(milliseconds: 300));
      expect(SoundService.instance.purrTriggerCount, equals(1));
    });
    test('SoundService.playMascotTap: Hana-chan -> furin, Si Kabuto -> gong, maskot lain -> uiTap', () {
      final svc = SoundService.instance;
      svc.resetMeowThrottle();
      addTearDown(svc.resetMeowThrottle);
      final t0 = DateTime(2026, 11, 14, 18, 0, 0);

      expect(
        svc.playMascotTap(PutarTheme.sakuraPink, now: t0, haptic: false),
        isTrue,
      );
      expect(svc.furinTriggerCount, equals(1));
      expect(svc.lastMascotSoundAsset, equals('audio/sakura/furin.wav'));

      // Throttle 600ms berlaku bersama lintas maskot.
      expect(
        svc.playMascotTap(
          PutarTheme.samuraiKumo,
          now: t0.add(const Duration(milliseconds: 599)),
          haptic: false,
        ),
        isFalse,
      );
      expect(svc.gongTriggerCount, equals(0));

      expect(
        svc.playMascotTap(
          PutarTheme.samuraiKumo,
          now: t0.add(const Duration(milliseconds: 600)),
          haptic: false,
        ),
        isTrue,
      );
      expect(svc.gongTriggerCount, equals(1));
      expect(svc.lastMascotSoundAsset, equals('audio/samurai/gong.wav'));

      expect(
        svc.playMascotTap(
          PutarTheme.batikSogan,
          now: t0.add(const Duration(milliseconds: 1200)),
          haptic: false,
        ),
        isTrue,
      );
      expect(
        svc.lastMascotSoundAsset,
        equals('audio/batik_sogan/gong_ageng.wav'),
      );
      expect(svc.furinTriggerCount, equals(1));
      expect(svc.gongTriggerCount, equals(1));
    });
  });

  group('T4: Musik Latar (BGM) Loop, Fade, Duck & Aturan Pemutaran', () {
    final svc = SoundService.instance;
    final fakeHandles = <_FakeBgmHandle>[];

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        'pj_friday_reminder_enabled': true,
        'pj_sound_enabled': true,
        'pj_vibration_enabled': true,
        'pj_sound_volume': 0.8,
        SoundService.bgmEnabledPrefsKey: false,
      });
      await SharedPreferences.getInstance();
      svc.resetBgmStateForTest();
      svc.resetMeowThrottle();
      await svc.setSoundPack(SoundService.defaultSoundPackId);
      await svc.setSoundEnabled(true);
      await svc.setVolume(0.8);
      await svc.setBgmEnabled(false);
      svc.resetBgmStateForTest();
      fakeHandles.clear();
      svc.bgmPlayerFactoryForTest = () {
        final handle = _FakeBgmHandle();
        fakeHandles.add(handle);
        return handle;
      };
    });

    tearDown(() async {
      svc.resetBgmStateForTest();
      await svc.setBgmEnabled(false);
      await svc.setSoundEnabled(true);
      await svc.setVolume(1.0);
      await svc.setSoundPack(SoundService.defaultSoundPackId);
    });

    test('mulai setelah splash, volume 25% dari efek, fade-in 800ms', () {
      fakeAsync((async) {
        svc.externalMusicActiveChecker = () async => false;
        svc.setSoundPack('sakura');
        async.flushMicrotasks();
        expect(svc.activeSoundPack, equals('sakura'));

        svc.setBgmEnabled(true);
        async.flushMicrotasks();
        expect(svc.isBgmEnabled, isTrue);
        // Splash belum selesai -> belum boleh mulai.
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStartCount, equals(0));

        svc.onSplashCompleted();
        async.flushMicrotasks();
        expect(svc.isSplashCompleted, isTrue);
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(1));
        expect(svc.bgmPlayerInstanceCount, equals(1));
        expect(svc.currentBgmVolume, closeTo(0.0, 1e-9));
        expect(svc.bgmTargetVolume, closeTo(0.2, 1e-9)); // 0.8 * 25%
        expect(fakeHandles, hasLength(1));
        expect(fakeHandles.single.playedAssets, equals(['audio/sakura/bgm.wav']));
        expect(fakeHandles.single.volumes.first, closeTo(0.0, 1e-9));

        final target = svc.bgmTargetVolume;
        async.elapse(const Duration(milliseconds: 400));
        expect(svc.currentBgmVolume, closeTo(target * 0.5, 0.008));
        async.elapse(const Duration(milliseconds: 200));
        expect(svc.currentBgmVolume, closeTo(target * 0.75, 0.008));
        async.elapse(const Duration(milliseconds: 199));
        expect(svc.currentBgmVolume, lessThan(target));
        async.elapse(const Duration(milliseconds: 1));
        expect(svc.currentBgmVolume, closeTo(target, 1e-9));
        expect(async.pendingTimers, isEmpty);

        svc.resetBgmStateForTest();
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('hanya mulai bila suara+Musik latar aktif, tema ber-bgm, dan tidak ada media lain', () {
      fakeAsync((async) {
        var externalActive = true;
        svc.externalMusicActiveChecker = () async => externalActive;

        svc.setSoundPack('samurai');
        async.flushMicrotasks();
        svc.setBgmEnabled(true);
        async.flushMicrotasks();
        svc.onSplashCompleted();
        async.flushMicrotasks();
        // Media eksternal (AudioManager.isMusicActive) memblokir BGM.
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStartCount, equals(0));

        externalActive = false;
        svc.setBgmEnabled(false);
        async.flushMicrotasks();
        svc.setBgmEnabled(true);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(1));

        // Sakelar "Suara" mati -> BGM berhenti; nyala lagi -> mulai lagi.
        svc.setSoundEnabled(false);
        async.flushMicrotasks();
        expect(svc.canPlayBgm, isFalse);
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStopCount, equals(1));
        svc.setSoundEnabled(true);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(2));

        // Ganti paket saat BGM aktif -> BGM direstart bersih (semua paket punya bgm).
        svc.setSoundPack(SoundService.defaultSoundPackId);
        async.flushMicrotasks();
        // Semua paket kini punya BGM; setelah ganti paket, BGM dimulai ulang.
        expect(svc.canPlayBgm, isTrue);
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(3));
        expect(svc.bgmStopCount, equals(2));

        svc.resetBgmStateForTest();
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('duck ke 40% selama 1,5 detik saat win_lolos / over_budget berbunyi', () {
      fakeAsync((async) {
        svc.externalMusicActiveChecker = () async => false;
        svc.setSoundPack('sakura');
        async.flushMicrotasks();
        svc.setBgmEnabled(true);
        async.flushMicrotasks();
        svc.onSplashCompleted();
        async.flushMicrotasks();
        async.elapse(const Duration(milliseconds: 800));
        final target = svc.bgmTargetVolume;
        expect(svc.currentBgmVolume, closeTo(target, 1e-9));
        expect(svc.isBgmPlaying, isTrue);

        svc.play(Sfx.winLolos, haptic: false);
        expect(svc.isBgmDucked, isTrue);
        expect(svc.bgmDuckCount, equals(1));
        expect(svc.currentBgmVolume, closeTo(target * 0.4, 1e-9));
        async.elapse(const Duration(milliseconds: 1499));
        expect(svc.isBgmDucked, isTrue);
        expect(svc.currentBgmVolume, closeTo(target * 0.4, 1e-9));
        async.elapse(const Duration(milliseconds: 1));
        expect(svc.isBgmDucked, isFalse);
        expect(svc.currentBgmVolume, closeTo(target, 1e-9));

        svc.play(Sfx.overBudget, haptic: false);
        expect(svc.bgmDuckCount, equals(2));
        expect(svc.isBgmDucked, isTrue);
        async.elapse(const Duration(milliseconds: 1000));
        // Suara hasil lain mereset durasi duck 1,5 detik.
        svc.play(Sfx.winLolos, haptic: false);
        expect(svc.bgmDuckCount, equals(3));
        async.elapse(const Duration(milliseconds: 1000));
        expect(svc.isBgmDucked, isTrue);
        async.elapse(const Duration(milliseconds: 500));
        expect(svc.isBgmDucked, isFalse);
        expect(svc.currentBgmVolume, closeTo(target, 1e-9));

        // Efek lain tidak menurunkan musik latar.
        svc.play(Sfx.uiTap, haptic: false);
        expect(svc.bgmDuckCount, equals(3));
        expect(svc.isBgmDucked, isFalse);
        expect(async.pendingTimers, isEmpty);

        svc.resetBgmStateForTest();
        async.flushMicrotasks();
      });
    });

    test('berhenti saat ke latar/ganti tema/toggle mati, loop 30 menit tanpa bocor', () {
      fakeAsync((async) {
        var externalActive = false;
        svc.externalMusicActiveChecker = () async => externalActive;
        svc.setSoundPack('samurai');
        async.flushMicrotasks();
        svc.setBgmEnabled(true);
        async.flushMicrotasks();
        svc.onSplashCompleted();
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmPlayerInstanceCount, equals(1));
        expect(svc.bgmStartCount, equals(1));

        // Aplikasi ke latar / panggilan masuk (inactive/paused) -> langsung stop.
        svc.handleAppLifecycleState(AppLifecycleState.inactive);
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.currentBgmVolume, closeTo(0.0, 1e-9));
        expect(svc.bgmStopCount, equals(1));
        svc.handleAppLifecycleState(AppLifecycleState.resumed);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(2));
        expect(svc.bgmPlayerInstanceCount, equals(1));

        svc.handleAppLifecycleState(AppLifecycleState.paused);
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStopCount, equals(2));
        svc.handleAppLifecycleState(AppLifecycleState.resumed);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(3));
        expect(svc.bgmPlayerInstanceCount, equals(1));
        async.elapse(const Duration(milliseconds: 800));

        // Ganti tema/paket suara -> pemutar lama berhenti & dibuang, pemutar
        // baru memakai bgm.wav paket baru.
        svc.setSoundPack('sakura');
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmPlayerInstanceCount, equals(2));
        expect(svc.bgmStartCount, equals(4));
        expect(svc.bgmStopCount, equals(3));

        svc.setBgmEnabled(false);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStopCount, equals(4));
        svc.setBgmEnabled(true);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(5));
        expect(svc.bgmPlayerInstanceCount, equals(2));
        async.elapse(const Duration(milliseconds: 800));

        // Saat media eksternal aktif, BGM tidak menyala di latar depan.
        svc.handleAppLifecycleState(AppLifecycleState.paused);
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStopCount, equals(5));
        externalActive = true;
        svc.handleAppLifecycleState(AppLifecycleState.resumed);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isFalse);
        expect(svc.bgmStartCount, equals(5));
        externalActive = false;
        svc.handleAppLifecycleState(AppLifecycleState.resumed);
        async.flushMicrotasks();
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.bgmStartCount, equals(6));
        async.elapse(const Duration(milliseconds: 800));

        // Simulasi 30 menit: loop native tidak membuat player/timer baru.
        async.elapse(const Duration(minutes: 30));
        expect(svc.isBgmPlaying, isTrue);
        expect(svc.currentBgmVolume, closeTo(svc.bgmTargetVolume, 1e-9));
        expect(svc.bgmPlayerInstanceCount, equals(2));
        expect(svc.bgmStartCount, equals(6));
        expect(async.pendingTimers, isEmpty);
        expect(fakeHandles, hasLength(2));
        expect(
          fakeHandles[0].playedAssets,
          everyElement(equals('audio/samurai/bgm.wav')),
        );
        expect(fakeHandles[0].playedAssets, isNotEmpty);
        expect(fakeHandles[0].disposed, isTrue);
        expect(
          fakeHandles[1].playedAssets,
          everyElement(equals('audio/sakura/bgm.wav')),
        );
        expect(fakeHandles[1].playedAssets, isNotEmpty);
        expect(fakeHandles[1].disposed, isFalse);

        svc.resetBgmStateForTest();
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('isExternalMusicActive membaca AudioManager.isMusicActive via platform channel', () async {
      const audioChannel =
          MethodChannel('com.putarjajan.putar_jajan/audio_manager');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockMethodCallHandler(audioChannel, null),
      );
      svc.resetBgmStateForTest();

      messenger.setMockMethodCallHandler(audioChannel, (call) async {
        expect(call.method, equals('isMusicActive'));
        return true;
      });
      expect(await svc.isExternalMusicActive(), isTrue);

      messenger.setMockMethodCallHandler(audioChannel, (call) async => false);
      expect(await svc.isExternalMusicActive(), isFalse);

      // Tanpa implementasi platform (headless) dianggap tidak ada media lain.
      messenger.setMockMethodCallHandler(audioChannel, null);
      expect(await svc.isExternalMusicActive(), isFalse);
    });

    test('sakelar Musik latar tersimpan di prefs & dipulihkan saat persiapan splash', () async {
      // Default mati bila kunci belum ada.
      SharedPreferences.setMockInitialValues({'pj_sound_volume': 0.8});
      var prefs = await SharedPreferences.getInstance();
      svc.resetBgmStateForTest();
      await svc.setSoundPack(SoundService.defaultSoundPackId);
      await svc.setSoundPack('kucing');
      await svc.prepareSplashJingle(prefs: prefs);
      expect(svc.isBgmEnabled, isFalse);

      await svc.setBgmEnabled(true);
      expect(svc.isBgmEnabled, isTrue);
      expect(prefs.getBool(SoundService.bgmEnabledPrefsKey), isTrue);

      // Simulasi peluncuran ulang: nilai tersimpan dibaca kembali.
      await svc.setSoundPack(SoundService.defaultSoundPackId);
      await svc.setSoundPack('kucing');
      await svc.prepareSplashJingle(prefs: prefs);
      expect(svc.isBgmEnabled, isTrue);

      await svc.setBgmEnabled(false);
      expect(prefs.getBool(SoundService.bgmEnabledPrefsKey), isFalse);
      svc.resetBgmStateForTest();
    });
  });

  group('T4: NotificationService Channel Per Tema & Rescheduling', () {
    test('channelConfigForTheme menjaga channel Pasar Malam & menyediakan channel unik 10 tema', () {
      final allChannelIds = <String>{};
      final allSmallIcons = <String>{};

      for (final theme in PutarTheme.registeredThemes) {
        final themeIds = <String>{};
        for (final slot in NotificationChannelSlot.values) {
          final cfg = NotificationService.channelConfigForTheme(theme, slot);
          themeIds.add(cfg.channelId);
          allChannelIds.add(cfg.channelId);
          allSmallIcons.add(cfg.smallIcon);

          expect(
            cfg.smallIcon,
            equals(NotificationService.smallIconForTheme(theme)),
          );
          if (theme.id == PutarTheme.pasarMalam.id) {
            expect(cfg.accentColor, equals(PutarTheme.kPasarMalamTomat));
          } else {
            expect(cfg.accentColor, equals(theme.primary));
          }

          if (slot == NotificationChannelSlot.ongoing) {
            expect(cfg.soundResource, isNull);
          } else if (theme.soundPackId == 'kucing') {
            expect(cfg.soundResource, endsWith('_kucing'));
          } else if (theme.soundPackId == 'sakura') {
            expect(cfg.soundResource, endsWith('_sakura'));
          } else if (theme.soundPackId == 'samurai') {
            expect(cfg.soundResource, endsWith('_samurai'));
          } else {
            expect(cfg.soundResource, isNotNull);
            expect(cfg.soundResource!.endsWith('_kucing'), isFalse);
            expect(cfg.soundResource!.endsWith('_sakura'), isFalse);
            expect(cfg.soundResource!.endsWith('_samurai'), isFalse);
          }
        }
        expect(themeIds.length, equals(5));
      }

      expect(allChannelIds.length, equals(50));
      expect(allSmallIcons.length, equals(10));
      expect(
        NotificationService.channelConfigForTheme(
          PutarTheme.pasarMalam,
          NotificationChannelSlot.warning,
        ).channelId,
        equals(NotificationService.channelWarningId),
      );
      expect(
        NotificationService.channelConfigForTheme(
          PutarTheme.kucingManis,
          NotificationChannelSlot.warning,
        ).channelId,
        equals(NotificationService.channelWarningKucingId),
      );
    });

    test('initialize mendaftarkan 50 channel (10 tema x 5 slot) & applyTheme menjadwalkan ulang Jumat', () async {
      final service = NotificationService.instance;
      await service.initialize(initialTheme: PutarTheme.pasarMalam);

      final createdChannels = recordedNotifCalls
          .where((c) => c.method == 'createNotificationChannel')
          .map((c) => Map<String, dynamic>.from(c.arguments as Map))
          .toList();

      expect(createdChannels.length, equals(50));
      final createdIds = createdChannels.map((m) => m['id'] as String).toSet();
      expect(createdIds.contains(NotificationService.channelWarningId), isTrue);
      expect(createdIds.contains(NotificationService.channelReminderId), isTrue);
      expect(createdIds.contains(NotificationService.channelWarningKucingId), isTrue);
      expect(createdIds.contains(NotificationService.channelReminderKucingId), isTrue);
      expect(createdIds.contains('channel_reminder_warung_senja_v1'), isTrue);
      expect(createdIds.contains('channel_reminder_pantai_santai_v1'), isTrue);
      expect(createdIds.contains('channel_reminder_arcade_retro_v1'), isTrue);
      expect(createdIds.contains('channel_warning_batik_sogan_v1'), isTrue);
      expect(createdIds.contains('channel_reminder_sawah_teduh_v1'), isTrue);
      expect(createdIds.contains('channel_warning_langit_candi_v1'), isTrue);
      expect(createdIds.contains('channel_reminder_sakura_pink_v1'), isTrue);
      expect(createdIds.contains('channel_warning_samurai_kumo_v1'), isTrue);

      final prefs = await SharedPreferences.getInstance();
      var expectedReschedules = 0;

      for (final theme in [
        PutarTheme.kucingManis,
        PutarTheme.warungSenja,
        PutarTheme.pantaiSantai,
        PutarTheme.arcadeRetro,
        PutarTheme.batikSogan,
        PutarTheme.sawahTeduh,
        PutarTheme.langitCandi,
        PutarTheme.sakuraPink,
        PutarTheme.samuraiKumo,
      ]) {
        recordedNotifCalls.clear();
        expectedReschedules++;

        await service.applyTheme(theme, prefs: prefs);
        expect(service.activeTheme.id, equals(theme.id));
        expect(service.applyThemeRescheduleCount, equals(expectedReschedules));

        final scheduleCalls = recordedNotifCalls
            .where((c) => c.method == 'zonedSchedule')
            .toList();
        expect(scheduleCalls.length, equals(1));
        final scheduledArgs =
            Map<String, dynamic>.from(scheduleCalls.first.arguments as Map);
        expect(
          scheduledArgs['title'],
          equals(theme.text(PutarCopyKeys.wheelWaiting)),
        );
        final platformSpecifics = Map<String, dynamic>.from(
          scheduledArgs['platformSpecifics'] as Map,
        );
        final expectedCfg = NotificationService.channelConfigForTheme(
          theme,
          NotificationChannelSlot.reminder,
        );
        expect(platformSpecifics['channelId'], equals(expectedCfg.channelId));
        expect(platformSpecifics['icon'], equals(expectedCfg.smallIcon));
        expect(platformSpecifics['sound'], equals(expectedCfg.soundResource));

        if (theme.id == PutarTheme.sakuraPink.id) {
          expect(
            platformSpecifics['sound'],
            equals('notif_reminder_sakura'),
          );
        } else if (theme.id == PutarTheme.samuraiKumo.id) {
          expect(
            platformSpecifics['sound'],
            equals('notif_reminder_samurai'),
          );
        } else if (theme.id == PutarTheme.batikSogan.id) {
          expect(platformSpecifics['sound'], equals('notif_reminder'));
        }
      }
    });

    test('showOngoingDateNotification & showStreakNotification memakai copy & channel tema aktif', () async {
      final service = NotificationService.instance;
      await service.initialize(initialTheme: PutarTheme.pasarMalam);
      final prefs = await SharedPreferences.getInstance();

      for (final theme in PutarTheme.registeredThemes) {
        if (theme.id != service.activeTheme.id) {
          await service.applyTheme(theme, prefs: prefs);
        }
        recordedNotifCalls.clear();
        await service.showOngoingDateNotification(
          remainingBudget: 36000,
          spentAmount: 64000,
          totalBudget: 100000,
        );
        await service.showStreakNotification(7);

        final showCalls = recordedNotifCalls
            .where((c) => c.method == 'show')
            .map((c) => Map<String, dynamic>.from(c.arguments as Map))
            .toList();
        expect(showCalls.length, equals(2));
        expect(
          showCalls.first['title'],
          startsWith(theme.text(PutarCopyKeys.trackerSubtitle)),
        );
        expect(
          showCalls.last['title'],
          equals(theme.text(PutarCopyKeys.streakWeeks, params: {'weeks': '7'})),
        );
      }
    });

    test('applyTheme tidak menjadwalkan ulang jika pengingat Jumat dimatikan', () async {
      SharedPreferences.setMockInitialValues({
        'pj_friday_reminder_enabled': false,
      });
      final prefs = await SharedPreferences.getInstance();
      final service = NotificationService.instance;
      await service.initialize(initialTheme: PutarTheme.pasarMalam);

      recordedNotifCalls.clear();
      await service.applyTheme(PutarTheme.kucingManis, prefs: prefs);

      expect(service.activeTheme.id, equals(PutarTheme.kucingManis.id));
      expect(service.applyThemeRescheduleCount, equals(0));
      expect(
        recordedNotifCalls.where((c) => c.method == 'zonedSchedule'),
        isEmpty,
      );
    });

    test('themeControllerProvider memicu perpindahan soundPack dan channel notifikasi', () async {
      final prefs = await SharedPreferences.getInstance();
      await NotificationService.instance.initialize(
        initialTheme: PutarTheme.pasarMalam,
      );

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          initialThemeProvider.overrideWithValue(PutarTheme.pasarMalam),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(themeControllerProvider).id, equals(PutarTheme.pasarMalam.id));
      expect(SoundService.instance.activeSoundPack, equals('pasar_malam'));

      await container
          .read(themeControllerProvider.notifier)
          .setTheme(PutarTheme.kucingManis);

      expect(container.read(themeControllerProvider).id, equals(PutarTheme.kucingManis.id));
      expect(SoundService.instance.activeSoundPack, equals('kucing'));
      expect(
        NotificationService.instance.activeTheme.id,
        equals(PutarTheme.kucingManis.id),
      );

      await container
          .read(themeControllerProvider.notifier)
          .setTheme(PutarTheme.warungSenja);
      expect(SoundService.instance.activeSoundPack, equals('warung_senja'));
      expect(
        NotificationService.instance.activeTheme.id,
        equals(PutarTheme.warungSenja.id),
      );

      await container
          .read(themeControllerProvider.notifier)
          .setTheme(PutarTheme.pasarMalam);

      expect(SoundService.instance.activeSoundPack, equals('pasar_malam'));
      expect(
        NotificationService.instance.activeTheme.id,
        equals(PutarTheme.pasarMalam.id),
      );
    });

    testWidgets('InAppBanner menggunakan StickerCard bertema pada Warung Senja tanpa overflow',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.buildTheme(PutarTheme.warungSenja),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: TextButton(
                  onPressed: () {
                    InAppBanner.show(
                      ctx,
                      title: 'Belum lunas, lewat Rp12.000',
                      subtitle: 'Total Rp212.000 dari Rp200.000',
                      category: InAppBannerCategory.budgetOver,
                    );
                  },
                  child: const Text('Trigger'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.byType(StickerCard), findsOneWidget);
      expect(find.text('Belum lunas, lewat Rp12.000'), findsOneWidget);
      expect(tester.takeException(), isNull);

      InAppBanner.dismiss();
      await tester.pump();
    });
  });
}
