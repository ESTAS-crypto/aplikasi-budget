import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:putar_jajan/core/group/services/group_auth_service.dart';
import 'package:putar_jajan/core/painters/logo_painter.dart';
import 'package:putar_jajan/core/painters/mochi_painter.dart';
import 'package:putar_jajan/core/theme/app_icon_service.dart';
import 'package:putar_jajan/core/theme/app_theme.dart';
import 'package:putar_jajan/core/theme/theme_controller.dart';
import 'package:putar_jajan/core/theme/theme_transition_overlay.dart';
import 'package:putar_jajan/features/wheel/brand_system_screen.dart';

void main() {
  group('readInitialThemeFromPrefs', () {
    test('defaults to Pasar Malam when prefs is null or empty', () {
      expect(readInitialThemeFromPrefs(null).id, PutarTheme.pasarMalam.id);
    });

    test('returns Pasar Malam when key is absent or unknown', () async {
      SharedPreferences.setMockInitialValues({});
      var prefs = await SharedPreferences.getInstance();
      expect(readInitialThemeFromPrefs(prefs).id, PutarTheme.pasarMalam.id);

      SharedPreferences.setMockInitialValues({
        kThemePreferenceKey: 'tema_tidak_dikenal',
      });
      prefs = await SharedPreferences.getInstance();
      expect(readInitialThemeFromPrefs(prefs).id, PutarTheme.pasarMalam.id);
    });

    test('loads persisted Kucing Manis theme id from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        kThemePreferenceKey: PutarTheme.kucingManis.id,
      });
      final prefs = await SharedPreferences.getInstance();
      final theme = readInitialThemeFromPrefs(prefs);
      expect(theme.id, PutarTheme.kucingManis.id);
      expect(theme.displayName, PutarTheme.kucingManis.displayName);
    });
  });

  group('ThemeController', () {
    test('updates state, persists selection, and fires callback', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final callbacks = <String>[];

      final controller = ThemeController(
        initialTheme: PutarTheme.pasarMalam,
        prefs: prefs,
        onThemeChanged: (theme) {
          callbacks.add(theme.id);
        },
      );

      expect(controller.state.id, PutarTheme.pasarMalam.id);

      await controller.setThemeById(PutarTheme.kucingManis.id);
      expect(controller.state.id, PutarTheme.kucingManis.id);
      expect(prefs.getString(kThemePreferenceKey), PutarTheme.kucingManis.id);
      expect(callbacks, [PutarTheme.kucingManis.id]);

      // Setting the same active theme id should be a no-op.
      await controller.setThemeById(PutarTheme.kucingManis.id);
      expect(callbacks, [PutarTheme.kucingManis.id]);

      await controller.setTheme(PutarTheme.pasarMalam);
      expect(controller.state.id, PutarTheme.pasarMalam.id);
      expect(prefs.getString(kThemePreferenceKey), PutarTheme.pasarMalam.id);
      expect(callbacks, [PutarTheme.kucingManis.id, PutarTheme.pasarMalam.id]);
    });

    test('falls back to Pasar Malam on unknown id', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final controller = ThemeController(
        initialTheme: PutarTheme.kucingManis,
        prefs: prefs,
      );

      await controller.setThemeById('unknown_theme_id');
      expect(controller.state.id, PutarTheme.pasarMalam.id);
      expect(prefs.getString(kThemePreferenceKey), PutarTheme.pasarMalam.id);
    });
  });

  group('PutarTheme.lerp', () {
    test('returns endpoints at t=0.0 and t=1.0 and interpolates at t=0.5', () {
      const a = PutarTheme.pasarMalam;
      const b = PutarTheme.kucingManis;

      final atZero = a.lerp(b, 0.0);
      expect(atZero.id, a.id);
      expect(atZero.bg, a.bg);
      expect(atZero.primary, a.primary);
      expect(atZero.borderWidth, closeTo(a.borderWidth, 0.0001));
      expect(atZero.iconStyle, a.iconStyle);

      final atMid = a.lerp(b, 0.5);
      expect(atMid.id, b.id);
      expect(atMid.bg, Color.lerp(a.bg, b.bg, 0.5));
      expect(atMid.primary, Color.lerp(a.primary, b.primary, 0.5));
      expect(
        atMid.cardRadius,
        closeTo((a.cardRadius + b.cardRadius) / 2, 0.0001),
      );
      expect(atMid.iconStyle, b.iconStyle);

      final atOne = a.lerp(b, 1.0);
      expect(atOne.id, b.id);
      expect(atOne.bg, b.bg);
      expect(atOne.primary, b.primary);
      expect(atOne.cardRadius, closeTo(b.cardRadius, 0.0001));
      expect(atOne.iconStyle, b.iconStyle);

      expect(a.lerp(null, 0.5).id, a.id);
    });
  });

  group('PutarCopyKeys & theme registry', () {
    double contrastRatio(Color a, Color b) {
      final l1 = a.computeLuminance();
      final l2 = b.computeLuminance();
      final lighter = l1 > l2 ? l1 : l2;
      final darker = l1 > l2 ? l2 : l1;
      return (lighter + 0.05) / (darker + 0.05);
    }

    test('all themes provide every required copy key and substitute params', () {
      expect(PutarTheme.allThemes.length, greaterThanOrEqualTo(10));
      expect(PutarThemeRegistry.entries.length, equals(10));
      expect(PutarTheme.registeredThemes.length, equals(10));

      final ids = PutarThemeRegistry.entries.map((e) => e.id).toSet();
      final shortIds = PutarThemeRegistry.entries.map((e) => e.shortId).toSet();
      expect(ids.length, equals(10));
      expect(shortIds.length, equals(10));
      expect(
        ids,
        containsAll([
          PutarTheme.pasarMalam.id,
          PutarTheme.kucingManis.id,
          PutarTheme.warungSenja.id,
          PutarTheme.pantaiSantai.id,
          PutarTheme.arcadeRetro.id,
          PutarTheme.batikSogan.id,
          PutarTheme.sawahTeduh.id,
          PutarTheme.langitCandi.id,
          PutarTheme.sakuraPink.id,
          PutarTheme.samuraiKumo.id,
        ]),
      );

      // Dukungan alias id singkat (Sn, Pt, Ar, Bk, Sw, Lc, Sk, Sm) & nama penuh
      expect(PutarTheme.byId('sn').id, PutarTheme.warungSenja.id);
      expect(PutarTheme.byId('Pt').id, PutarTheme.pantaiSantai.id);
      expect(PutarTheme.byId('AR').id, PutarTheme.arcadeRetro.id);
      expect(PutarTheme.byId('bk').id, PutarTheme.batikSogan.id);
      expect(PutarTheme.byId('sw').id, PutarTheme.sawahTeduh.id);
      expect(PutarTheme.byId('lc').id, PutarTheme.langitCandi.id);
      expect(PutarTheme.byId('sk').id, PutarTheme.sakuraPink.id);
      expect(PutarTheme.byId('sm').id, PutarTheme.samuraiKumo.id);
      expect(PutarThemeRegistry.byId('warung_senja').id, PutarTheme.warungSenja.id);

      for (final theme in PutarThemeRegistry.themes) {
        expect(theme.id, isNotEmpty);
        expect(theme.displayName, isNotEmpty);
        expect(theme.fontFamily, isNotEmpty);
        expect(theme.wheelPalette.length, equals(8));
        for (final key in PutarCopyKeys.requiredKeys) {
          expect(
            theme.copy.containsKey(key),
            isTrue,
            reason: '${theme.id} missing copy key: $key',
          );
          final resolved = theme.text(
            key,
            params: const {'amount': '50.000', 'weeks': '3'},
          );
          expect(resolved, isNotEmpty);
          expect(resolved, isNot(contains('{')));
          expect(resolved, isNot(contains('}')));
        }
      }
    });

    test('all 10 themes satisfy WCAG AA & Section 12 token specs', () {
      for (final theme in PutarThemeRegistry.themes) {
        expect(
          contrastRatio(theme.textSecondary, theme.bg),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.id} textSecondary/bg contrast too low',
        );
        expect(
          contrastRatio(theme.textSecondary, theme.surface),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.id} textSecondary/surface contrast too low',
        );
        expect(
          contrastRatio(theme.ink, theme.bg),
          greaterThanOrEqualTo(4.5),
          reason: '${theme.id} ink/bg contrast too low',
        );
        for (int i = 0; i < theme.wheelPalette.length; i++) {
          expect(
            contrastRatio(theme.effectiveWheelLabelColor, theme.wheelPalette[i]),
            greaterThanOrEqualTo(4.5),
            reason: '${theme.id} wheelLabel/wheelPalette[$i] contrast too low',
          );
        }
      }

      // Token persis Bagian 12 untuk 3 tema baru
      const sn = PutarTheme.warungSenja;
      expect(sn.ink, const Color(0xFF3A1F14));
      expect(sn.bg, const Color(0xFFFFE8CF));
      expect(sn.fontFamily, 'Nunito');
      expect(sn.cardRadius, 20.0);
      expect(sn.pillButtonRadius, 29.0);
      expect(sn.standardShadowOffset, const Offset(4, 4));
      expect(sn.mascot, PutarMascotKind.buMangkok);
      expect(sn.screenDecor, PutarScreenDecor.awning);
      expect(sn.wheelDecor, PutarWheelDecor.bulbs);
      expect(sn.backgroundPattern, PutarBackgroundPattern.batik);
      expect(sn.cardDecor, PutarCardDecor.dashedInnerStitch);
      expect(sn.celebration, PutarCelebrationStyle.chiliStamps);

      const pt = PutarTheme.pantaiSantai;
      expect(pt.ink, const Color(0xFF0F2E4D));
      expect(pt.bg, const Color(0xFFE6F6FB));
      expect(pt.fontFamily, 'Quicksand');
      expect(pt.cardRadius, 28.0);
      expect(pt.pillButtonRadius, 29.0);
      expect(pt.standardShadowOffset, const Offset(0, 5));
      expect(pt.mascot, PutarMascotKind.kepi);
      expect(pt.screenDecor, PutarScreenDecor.wave);
      expect(pt.wheelDecor, PutarWheelDecor.lifebuoy);
      expect(pt.backgroundPattern, PutarBackgroundPattern.beachGradient);
      expect(pt.celebration, PutarCelebrationStyle.beachBubbles);

      const ar = PutarTheme.arcadeRetro;
      expect(ar.ink, const Color(0xFF1B1B3A));
      expect(ar.bg, const Color(0xFFEAF4D3));
      expect(ar.fontFamily, 'PixelifySans');
      expect(ar.cardRadius, 4.0);
      expect(ar.chipRadius, 4.0);
      expect(ar.pillButtonRadius, 4.0);
      expect(ar.standardShadowOffset, const Offset(4, 4));
      expect(ar.mascot, PutarMascotKind.pixelCoin);
      expect(ar.screenDecor, PutarScreenDecor.arcadeHud);
      expect(ar.wheelDecor, PutarWheelDecor.arcadeFrame);
      expect(ar.backgroundPattern, PutarBackgroundPattern.arcadeGridScan);
      expect(ar.progressStyle, PutarProgressStyle.segmentedBlocks);
      expect(ar.cardDecor, PutarCardDecor.doubleFrame);
      expect(ar.celebration, PutarCelebrationStyle.pixelClear);
    });

    test('ThemeController persists and restores Warung Senja, Pantai Santai & Arcade Retro', () async {
      for (final target in [
        PutarTheme.warungSenja,
        PutarTheme.pantaiSantai,
        PutarTheme.arcadeRetro,
      ]) {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = ThemeController(
          initialTheme: PutarTheme.pasarMalam,
          prefs: prefs,
        );
        await controller.setTheme(target);
        expect(controller.state.id, equals(target.id));
        expect(prefs.getString(kThemePreferenceKey), equals(target.id));
        expect(readInitialThemeFromPrefs(prefs).id, equals(target.id));
        controller.dispose();
      }
    });
  });

  group('AppIconService & smooth theme transitions', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      AppIconService.instance.resetForTest();
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.putarjajan.putar_jajan/app_icon'),
        null,
      );
      AppIconService.instance.resetForTest();
    });

    test('AppIconService invokes native setLauncherTheme on theme changes', () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
        const MethodChannel('com.putarjajan.putar_jajan/app_icon'),
        (call) async {
          calls.add(call);
          return true;
        },
      );

      for (final target in [
        PutarTheme.kucingManis,
        PutarTheme.warungSenja,
        PutarTheme.pantaiSantai,
        PutarTheme.arcadeRetro,
        PutarTheme.pasarMalam,
      ]) {
        final ok = await AppIconService.instance.applyTheme(target);
        expect(ok, isTrue);
        expect(AppIconService.instance.lastAppliedThemeId, target.id);
      }

      // Duplicate call without force should be a clean no-op.
      await AppIconService.instance.applyTheme(PutarTheme.pasarMalam);
      expect(calls.length, 5);
      expect(calls[0].method, 'setLauncherTheme');
      expect(
        calls.map((c) => (c.arguments as Map)['themeId']).toList(),
        equals([
          PutarTheme.kucingManis.id,
          PutarTheme.warungSenja.id,
          PutarTheme.pantaiSantai.id,
          PutarTheme.arcadeRetro.id,
          PutarTheme.pasarMalam.id,
        ]),
      );
    });

    test('AppIconService handles MissingPluginException gracefully', () async {
      final result = await AppIconService.instance.setLauncherTheme(
        PutarTheme.kucingManis.id,
      );
      expect(result, isFalse);
    });

    test('ThemeController emits ThemeTransitionSignal with tap origin', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = ThemeController(
        initialTheme: PutarTheme.pasarMalam,
        prefs: prefs,
      );
      addTearDown(controller.dispose);

      const tapPoint = Offset(144, 520);
      await controller.setTheme(PutarTheme.kucingManis, origin: tapPoint);

      final signal = controller.transitionSignalListenable.value;
      expect(signal, isNotNull);
      expect(signal!.fromTheme.id, PutarTheme.pasarMalam.id);
      expect(signal.toTheme.id, PutarTheme.kucingManis.id);
      expect(signal.origin, tapPoint);
      expect(signal.seq, 1);
    });

    testWidgets(
      'ThemeTransitionOverlay animates on every repeated & rapid theme switch and respects disableAnimations',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final controller = ThemeController(
          initialTheme: PutarTheme.pasarMalam,
          prefs: prefs,
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: false),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ThemeTransitionOverlay(
                signalListenable: controller.transitionSignalListenable,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );

        final overlayFinder = find.byKey(
          const ValueKey('theme_transition_visual_layer'),
        );
        expect(overlayFinder, findsNothing);

        // Pergantian ke-1: Pasar Malam -> Kucing Manis
        await controller.setTheme(
          PutarTheme.kucingManis,
          origin: const Offset(100, 200),
        );
        await tester.pump(const Duration(milliseconds: 220));
        expect(overlayFinder, findsOneWidget);
        await tester.pumpAndSettle();
        expect(overlayFinder, findsNothing);

        // Pergantian ke-2 setelah selesai: Kucing Manis -> Pasar Malam
        await controller.setTheme(
          PutarTheme.pasarMalam,
          origin: const Offset(220, 200),
        );
        await tester.pump(const Duration(milliseconds: 220));
        expect(overlayFinder, findsOneWidget);
        await tester.pumpAndSettle();
        expect(overlayFinder, findsNothing);

        // Pergantian ke-3 berturut-turut: Pasar Malam -> Kucing Manis
        await controller.setTheme(
          PutarTheme.kucingManis,
          origin: const Offset(100, 200),
        );
        await tester.pump(const Duration(milliseconds: 220));
        expect(overlayFinder, findsOneWidget);

        // Pergantian cepat ke-4 di tengah animasi ke-3 (sebelum selesai)
        await controller.setTheme(
          PutarTheme.pasarMalam,
          origin: const Offset(220, 200),
        );
        await tester.pump(const Duration(milliseconds: 220));
        expect(overlayFinder, findsOneWidget);
        await tester.pumpAndSettle();
        expect(overlayFinder, findsNothing);

        // When disableAnimations is true, overlay should skip animation layers.
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: ThemeTransitionOverlay(
                signalListenable: controller.transitionSignalListenable,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        await controller.setTheme(PutarTheme.kucingManis);
        await tester.pump(const Duration(milliseconds: 150));
        expect(overlayFinder, findsNothing);
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'LogoWidget morphs smoothly across all 5 theme mascots',
      (tester) async {
        var activeTheme = PutarTheme.pasarMalam;
        late void Function(VoidCallback) setHostState;

        await tester.pumpWidget(
          StatefulBuilder(
            builder: (context, setState) {
              setHostState = setState;
              return MaterialApp(
                theme: AppTheme.buildTheme(activeTheme),
                themeAnimationDuration: const Duration(milliseconds: 580),
                home: const Scaffold(
                  body: Center(
                    child: LogoWidget(size: 64, animate: false),
                  ),
                ),
              );
            },
          ),
        );

        expect(find.bySemanticsLabel('Logo Putar Jajan'), findsOneWidget);
        expect(find.byType(MochiWidget), findsNothing);

        for (final expected in <(PutarTheme, String)>[
          (PutarTheme.kucingManis, 'Mochi'),
          (PutarTheme.warungSenja, 'Bu Mangkok'),
          (PutarTheme.pantaiSantai, 'Kepi'),
          (PutarTheme.arcadeRetro, 'Koin Pixel'),
        ]) {
          setHostState(() => activeTheme = expected.$1);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pumpAndSettle();

          expect(find.bySemanticsLabel(expected.$2), findsOneWidget);
          expect(find.bySemanticsLabel('Logo Putar Jajan'), findsNothing);
        }
      },
    );

    testWidgets(
      'BrandSystemScreen renders Kucing Manis palette, copy, and Mochi variants',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.buildTheme(PutarTheme.kucingManis),
            home: const BrandSystemScreen(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Sakura'), findsOneWidget);
        expect(find.text('Pistachio'), findsOneWidget);
        expect(
          find.textContaining('Mochi si kucing karamel penunggu jajan'),
          findsOneWidget,
        );
        expect(find.textContaining('Font Fredoka'), findsOneWidget);
      },
    );

    testWidgets(
      'Global MaterialApp ThemeTransitionOverlay replays reliably via ProviderScope across repeated switches',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              initialThemeProvider.overrideWithValue(PutarTheme.pasarMalam),
            ],
            child: Consumer(
              builder: (context, ref, _) {
                final active = ref.watch(themeControllerProvider);
                return MaterialApp(
                  theme: AppTheme.buildTheme(active),
                  themeAnimationDuration: const Duration(milliseconds: 580),
                  themeAnimationCurve: Curves.easeInOutCubic,
                  builder: (context, child) {
                    return ThemeTransitionOverlay(
                      child: child ?? const SizedBox(),
                    );
                  },
                  home: Scaffold(
                    body: Center(
                      child: GestureDetector(
                        key: const ValueKey('toggle_theme_btn'),
                        onTapDown: (d) {},
                        onTap: () {
                          final themes = PutarTheme.registeredThemes;
                          final current = ref.read(themeControllerProvider);
                          final idx = themes.indexWhere(
                            (e) => e.id == current.id,
                          );
                          final next = themes[(idx + 1) % themes.length];
                          ref.read(themeControllerProvider.notifier).setTheme(
                                next,
                                origin: const Offset(150, 300),
                              );
                        },
                        child: Text(active.displayName),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );

        final overlayFinder = find.byKey(
          const ValueKey('theme_transition_visual_layer'),
        );
        final btnFinder = find.byKey(const ValueKey('toggle_theme_btn'));

        // Uji putar penuh melewati seluruh tema via MaterialApp.builder
        for (int i = 0; i < PutarTheme.registeredThemes.length; i++) {
          await tester.tap(btnFinder);
          await tester.pump(const Duration(milliseconds: 200));
          expect(
            overlayFinder,
            findsOneWidget,
            reason: 'Overlay harus tampil pada pergantian tema ke-${i + 1}',
          );
          await tester.pumpAndSettle();
          expect(overlayFinder, findsNothing);
        }
      },
    );
  });
}

