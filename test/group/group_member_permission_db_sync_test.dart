import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:putar_jajan/core/group/models/group_event_model.dart';
import 'package:putar_jajan/core/group/models/group_member_model.dart';
import 'package:putar_jajan/core/group/models/group_model.dart';
import 'package:putar_jajan/core/group/services/group_auth_service.dart';
import 'package:putar_jajan/core/group/services/group_game_service.dart';
import 'package:putar_jajan/core/group/services/group_service.dart';
import 'package:putar_jajan/core/group/widgets/group_go_to_notes_button.dart';
import 'package:putar_jajan/core/group/widgets/scope_switcher.dart';
import 'package:putar_jajan/core/theme/app_theme.dart';
import 'package:putar_jajan/features/group/screens/group_capsule_screen.dart';
import 'package:putar_jajan/features/group/screens/group_coin_screen.dart';
import 'package:putar_jajan/features/group/screens/group_dice_screen.dart';
import 'package:putar_jajan/features/group/screens/group_envelope_screen.dart';
import 'package:putar_jajan/features/group/screens/group_notes_view.dart';
import 'package:putar_jajan/features/group/screens/group_wheel_view.dart';

/// Server HTTP lokal ringan yang meniru endpoint PostgREST Supabase
/// untuk menguji penyimpanan & sinkronisasi mode grup secara end-to-end.
class _FakeSupabaseServer {
  late HttpServer _server;
  String get baseUrl => 'http://127.0.0.1:${_server.port}';

  final Map<String, Map<String, dynamic>> groups = {};
  final Map<String, Map<String, dynamic>> events = {};
  final Map<String, Map<String, dynamic>> sessions = {};
  final Map<String, Map<String, dynamic>> notes = {};

  bool rejectEventSessionIdColumn = false;
  bool rejectFixedBudgetColumn = false;
  int failNextGroupActiveSessionUpdates = 0;
  int groupsGetCount = 0;
  int groupsPatchCount = 0;

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen(_handleRequest);
  }

  Future<void> close() async {
    try {
      await _server.close(force: true);
    } catch (_) {}
  }

  String? _eqFilter(Uri uri, String key) {
    final raw = uri.queryParameters[key];
    if (raw != null && raw.startsWith('eq.')) {
      return raw.substring(3);
    }
    return null;
  }

  Future<void> _sendJson(
    HttpResponse res,
    int statusCode,
    dynamic body,
  ) async {
    try {
      res.persistentConnection = false;
      res.statusCode = statusCode;
      res.headers.contentType = ContentType.json;
      if (body != null) {
        res.write(jsonEncode(body));
      }
      await res.close();
    } catch (_) {}
  }

  Future<void> _handleRequest(HttpRequest req) async {
    try {
      final rawBody = await utf8.decoder.bind(req).join();
      final dynamic parsedBody =
          rawBody.trim().isNotEmpty ? jsonDecode(rawBody) : null;
      final path = req.uri.path;
      final table = path.split('/').where((s) => s.isNotEmpty).lastOrNull ?? '';
      final isSingle =
          (req.headers.value('accept') ?? '').contains('vnd.pgrst.object+json');

      if (table == 'groups') {
        final eqId = _eqFilter(req.uri, 'id');
        if (req.method == 'GET') {
          groupsGetCount++;
          final list = eqId != null
              ? (groups[eqId] != null ? [groups[eqId]!] : <Map<String, dynamic>>[])
              : groups.values.toList();
          if (isSingle) {
            if (list.isEmpty) {
              await _sendJson(req.response, 406, {
                'code': 'PGRST116',
                'message': '0 rows',
              });
              return;
            }
            await _sendJson(req.response, 200, list.first);
            return;
          }
          await _sendJson(req.response, 200, list);
          return;
        }

        if (req.method == 'POST' && parsedBody is Map) {
          final row = Map<String, dynamic>.from(parsedBody);
          final id = row['id'].toString();
          groups[id] = {
            'wheel_slots': null,
            'budget_mode': 'game',
            'fixed_budget': 200000,
            'spin_policy': 'owner',
            ...row,
          };
          await _sendJson(req.response, 201, [groups[id]]);
          return;
        }

        if (req.method == 'PATCH' && eqId != null && parsedBody is Map) {
          groupsPatchCount++;
          final patch = Map<String, dynamic>.from(parsedBody);
          if (rejectFixedBudgetColumn && patch.containsKey('fixed_budget')) {
            await _sendJson(req.response, 400, {
              'code': '42703',
              'message': 'column fixed_budget does not exist',
            });
            return;
          }
          if (failNextGroupActiveSessionUpdates > 0 &&
              patch.containsKey('active_session')) {
            failNextGroupActiveSessionUpdates--;
            await _sendJson(req.response, 500, {'message': 'Transient DB failure'});
            return;
          }
          final existing = groups[eqId] ?? {'id': eqId};
          groups[eqId] = {...existing, ...patch};
          await _sendJson(req.response, 200, [groups[eqId]]);
          return;
        }
      }

      if (table == 'group_events') {
        final eqGid = _eqFilter(req.uri, 'gid');
        if (req.method == 'GET') {
          final list = events.values
              .where((e) => eqGid == null || e['gid'] == eqGid)
              .toList();
          await _sendJson(req.response, 200, list);
          return;
        }
        if (req.method == 'POST' && parsedBody is Map) {
          final row = Map<String, dynamic>.from(parsedBody);
          if (rejectEventSessionIdColumn && row.containsKey('session_id')) {
            await _sendJson(req.response, 400, {
              'code': 'PGRST204',
              'message': "Could not find the 'session_id' column of 'group_events'",
            });
            return;
          }
          final id = row['id'].toString();
          events[id] = row;
          await _sendJson(req.response, 201, [row]);
          return;
        }
      }

      if (table == 'group_sessions') {
        final eqId = _eqFilter(req.uri, 'id');
        if (req.method == 'GET') {
          final list = eqId != null
              ? (sessions[eqId] != null
                  ? [sessions[eqId]!]
                  : <Map<String, dynamic>>[])
              : sessions.values.toList();
          await _sendJson(req.response, 200, list);
          return;
        }
        if (req.method == 'POST' && parsedBody is Map) {
          final row = Map<String, dynamic>.from(parsedBody);
          final id = row['id'].toString();
          sessions[id] = row;
          await _sendJson(req.response, 201, [row]);
          return;
        }
      }

      if (table == 'group_notes') {
        final eqGid = _eqFilter(req.uri, 'gid');
        if (req.method == 'GET') {
          final list = notes.values
              .where((n) => eqGid == null || n['gid'] == eqGid)
              .toList();
          await _sendJson(req.response, 200, list);
          return;
        }
        if (req.method == 'POST' && parsedBody is Map) {
          final row = Map<String, dynamic>.from(parsedBody);
          final id = row['id'].toString();
          notes[id] = row;
          await _sendJson(req.response, 201, [row]);
          return;
        }
      }

      await _sendJson(req.response, 200, []);
    } catch (_) {
      try {
        await req.response.close();
      } catch (_) {}
    }
  }
}

class _RealLocalHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  HttpOverrides? previousHttpOverrides;

  setUpAll(() {
    previousHttpOverrides = HttpOverrides.current;
    HttpOverrides.global = _RealLocalHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = previousHttpOverrides;
  });

  const testGid = 'grp_perm_sync_test';
  const ownerUid = 'uid_owner_sync';
  const guestUid = 'uid_guest_sync';

  late SharedPreferences prefs;
  late _FakeSupabaseServer server;
  late SupabaseClient supabase;
  late GroupAuthService authService;
  late GroupService groupService;
  late GroupGameService gameService;

  Future<void> switchUser(String uid, String name) async {
    await prefs.setString(GroupAuthService.keyFallbackUid, uid);
    await prefs.setString(GroupAuthService.keyDisplayName, name);
    authService = GroupAuthService(auth: null, prefs: prefs);
    groupService = GroupService(
      firestore: null,
      supabase: supabase,
      authService: authService,
      prefs: prefs,
    );
    await groupService.setActiveGroupId(testGid);
    gameService = GroupGameService(
      groupService: groupService,
      authService: authService,
    );
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    server = _FakeSupabaseServer();
    await server.start();
    supabase = SupabaseClient(server.baseUrl, 'test-anon-key');
    await switchUser(ownerUid, 'Raka (Owner)');
    server.groups[testGid] = {
      'id': testGid,
      'name': 'Grup Ngedate',
      'owner_uid': ownerUid,
      'code': 'SYNC99',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'member_count': 2,
      'active_session': null,
      'budget_mode': 'game',
      'fixed_budget': 200000,
      'spin_policy': 'owner',
      'wheel_slots': [30000, 50000, 75000, 100000],
    };
  });

  tearDown(() async {
    groupService.dispose();
    try {
      await supabase.dispose();
    } catch (_) {}
    await server.close();
  });

  group('Non-owner / Guest Permission -> Play Game -> Catatan & DB Sync', () {
    test(
      '1. Pemilik beri izin spin_policy=all walau ada kolom gagal, tamu dengan cache owner lama bisa memutar & masuk ke DB',
      () async {
        server.rejectFixedBudgetColumn = true;
        // Simulasikan tamu punya cache lokal lama dengan spinPolicy='owner'
        await switchUser(guestUid, 'Budi (Tamu)');
        await groupService.saveLocalGroup(
          GroupModel(
            id: testGid,
            name: 'Grup Ngedate',
            ownerUid: ownerUid,
            code: 'SYNC99',
            createdAt: DateTime.now(),
            playPolicy: 'owner',
          ),
        );

        // Pemilik memberi izin Semua Anggota (walau fixed_budget gagal kolom)
        await switchUser(ownerUid, 'Raka (Owner)');
        await groupService.updateGroupBudgetSettings(
          gid: testGid,
          budgetMode: 'game',
          fixedBudget: 250000,
          spinPolicy: 'all',
          wheelSlots: [30000, 50000, 75000, 100000],
        );
        expect(server.groups[testGid]!['spin_policy'], equals('all'));

        // Tamu memutar roda / bermain meski cache lokal sebelumnya 'owner'
        await switchUser(guestUid, 'Budi (Tamu)');
        server.rejectEventSessionIdColumn = true;

        final claimRes = await gameService.claimSessionAndWriteResult(
          gid: testGid,
          game: 'wheel',
          amount: 75000,
          detail: const {'slot_index': 2, 'amount': 75000},
        );

        expect(claimRes.success, isTrue);
        expect(claimRes.activeSession, isNotNull);
        expect(claimRes.activeSession!.budget, equals(75000));
        expect(claimRes.activeSession!.startedByUid, equals(guestUid));

        // Pastikan benar-benar tersimpan ke DB remote (groups, group_sessions, group_events fallback)
        final remoteGroup = server.groups[testGid]!;
        expect(remoteGroup['active_session'], isNotNull);
        final remoteActive = Map<String, dynamic>.from(
          remoteGroup['active_session'] as Map,
        );
        expect(remoteActive['budget'], equals(75000));
        expect(remoteActive['startedByUid'], equals(guestUid));

        expect(server.sessions[claimRes.activeSession!.sessionId], isNotNull);
        expect(
          server.sessions[claimRes.activeSession!.sessionId]!['budget'],
          equals(75000),
        );
        expect(server.events.values.any((e) => e['type'] == 'game_result'), isTrue);

        // Pastikan Catatan lokal & provider langsung mendeteksi sesi aktif
        final effective = groupService.getEffectiveActiveSession(testGid);
        expect(effective?.sessionId, equals(claimRes.activeSession!.sessionId));
        expect(effective?.budget, equals(75000));
      },
    );

    test(
      '2. Clock skew end_session masa depan tidak menghapus sesi baru milik tamu dari Catatan maupun DB',
      () async {
        // Sesi lama diakhiri oleh pemilik dengan jam HP +5 menit ke depan
        final skewedEndTime = DateTime.now().add(const Duration(minutes: 5));
        final oldEndEvt = GroupEventModel(
          eventId: 'evt_end_skewed',
          type: GroupEventType.sessionEnd,
          actorUid: ownerUid,
          actorName: 'Raka (Owner)',
          summary: 'Raka menyelesaikan date: Lolos',
          payload: {
            'action': 'end_session',
            'sessionId': 'sess_old_ended',
            'endedSessionId': 'sess_old_ended',
            'endedAt': skewedEndTime.millisecondsSinceEpoch,
            'budget': 50000,
            'totalSpent': 20000,
            'status': 'lolos',
          },
          createdAt: skewedEndTime,
        );
        await prefs.setString(
          'local_events_$testGid',
          jsonEncode([oldEndEvt.toMap()]),
        );
        server.groups[testGid]!['spin_policy'] = 'all';

        // Tamu memutar roda dengan jam perangkat lokal normal (lebih lambat dari jam pemilik)
        await switchUser(guestUid, 'Budi (Tamu)');
        final localResult = await gameService.claimSessionAndWriteResult(
          gid: testGid,
          game: 'wheel',
          amount: 100000,
        );
        expect(localResult.success, isTrue);

        // Walaupun end_session lama ber-timestamp +5 menit, sesi baru TIDAK boleh dianggap selesai
        final newSess = localResult.activeSession!;
        expect(groupService.isSessionEnded(testGid, newSess), isFalse);
        expect(
          groupService.getEffectiveActiveSession(testGid)?.sessionId,
          equals(newSess.sessionId),
        );
        expect(
          groupService.recoverActiveSessionFromEvents(testGid)?.sessionId,
          equals(newSess.sessionId),
        );

        // Tamu mencatat pengeluaran langsung di sesi ini -> langsung masuk & tersimpan ke DB
        final noteId = await groupService.addNote(
          gid: testGid,
          sessionId: newSess.sessionId,
          title: 'Boba Caramel',
          amount: 28000,
          sessionBudget: 100000,
        );
        await Future<void>.delayed(const Duration(milliseconds: 120));

        expect(
          groupService.getLocalNotes(testGid).any((n) => n.noteId == noteId),
          isTrue,
        );
        expect(server.notes[noteId], isNotNull);
        expect(server.notes[noteId]!['amount'], equals(28000));
        expect(server.notes[noteId]!['session_id'], equals(newSess.sessionId));
      },
    );

    test(
      '3. Jika update active_session ke Supabase sempat gagal sementara, fetchGroup otomatis menyinkronkan ulang ke DB',
      () async {
        server.groups[testGid]!['spin_policy'] = 'all';
        server.failNextGroupActiveSessionUpdates = 1;

        await switchUser(guestUid, 'Budi (Tamu)');
        final claimRes = await gameService.claimSessionAndWriteResult(
          gid: testGid,
          game: 'dice',
          amount: 90000,
        );

        expect(claimRes.success, isTrue);
        // Lokal langsung tampil, remote groups belum terupdate karena transient 500
        expect(
          groupService.getEffectiveActiveSession(testGid)?.budget,
          equals(90000),
        );
        expect(server.groups[testGid]!['active_session'], isNull);

        // Polling / fetchGroup berikutnya otomatis me-retry penyimpanan active_session ke Supabase DB
        final refreshed = await groupService.fetchGroup(testGid);
        expect(refreshed?.activeSession?.budget, equals(90000));
        expect(server.groups[testGid]!['active_session'], isNotNull);
        expect(
          (server.groups[testGid]!['active_session'] as Map)['budget'],
          equals(90000),
        );
      },
    );

    testWidgets(
      '4. GroupNotesView langsung menampilkan budget & Catat jajan setelah tamu memutar roda walau ada clock skew end_session lama',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        server.groups[testGid]!['spin_policy'] = 'all';
        final skewedEnd = GroupEventModel(
          eventId: 'evt_skew_ui',
          type: GroupEventType.sessionEnd,
          actorUid: ownerUid,
          actorName: 'Raka (Owner)',
          summary: 'Raka menyelesaikan date: Lolos',
          payload: {
            'action': 'end_session',
            'sessionId': 'sess_old_ui',
            'endedSessionId': 'sess_old_ui',
          },
          createdAt: DateTime.now().add(const Duration(minutes: 4)),
        );
        await prefs.setString(
          'local_events_$testGid',
          jsonEncode([skewedEnd.toMap()]),
        );

        await switchUser(guestUid, 'Budi (Tamu)');
        final testMembers = [
          GroupMemberModel(
            uid: ownerUid,
            name: 'Raka (Owner)',
            colorIndex: 0,
            role: 'owner',
            joinedAt: DateTime.now(),
            lastReadAt: DateTime.now(),
          ),
          GroupMemberModel(
            uid: guestUid,
            name: 'Budi (Tamu)',
            colorIndex: 1,
            role: 'member',
            joinedAt: DateTime.now(),
            lastReadAt: DateTime.now(),
          ),
        ];
        await prefs.setString(
          'local_members_$testGid',
          jsonEncode(testMembers.map((m) => m.toMap()).toList()),
        );

        final claimRes = await tester.runAsync(
          () => gameService.claimSessionAndWriteResult(
            gid: testGid,
            game: 'wheel',
            amount: 120000,
          ),
        );
        expect(claimRes!.success, isTrue);

        // Gunakan GroupService lokal untuk widget stream agar FakeAsync tidak membuka WebSocket
        final localViewGroupService = GroupService(
          firestore: null,
          supabase: null,
          authService: authService,
          prefs: prefs,
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              groupAuthServiceProvider.overrideWithValue(authService),
              groupServiceProvider.overrideWithValue(localViewGroupService),
              groupGameServiceProvider.overrideWithValue(gameService),
              activeGroupIdProvider.overrideWith((ref) => testGid),
              appScopeProvider.overrideWith((ref) => AppScope.grup),
              unreadActivityCountProvider.overrideWithValue(0),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const GroupNotesView(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        expect(find.text('Belum ada sesi roda yang diputar'), findsNothing);
        expect(find.text('SISA BUDGET GRUP'), findsOneWidget);
        expect(find.textContaining('Rp120.000'), findsWidgets);
        expect(find.text('Catat jajan'), findsOneWidget);

        localViewGroupService.dispose();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      '5. Semua 5 layar game menampilkan tombol + CATAT BELANJA / JAJAN untuk tamu setelah sesi budget aktif',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await switchUser(guestUid, 'Budi (Tamu)');
        final activeGroup = GroupModel(
          id: testGid,
          name: 'Grup Ngedate',
          ownerUid: ownerUid,
          code: 'SYNC99',
          createdAt: DateTime.now(),
          playPolicy: 'all',
          lockPolicy: 'lock',
          activeSession: GroupSessionModel(
            sessionId: 'sess_guest_win',
            gid: testGid,
            budget: 85000,
            game: 'wheel',
            startedByUid: guestUid,
            startedByName: 'Budi (Tamu)',
            startedAt: DateTime.now(),
            locked: true,
          ),
        );
        await groupService.saveLocalGroup(activeGroup);

        final members = [
          GroupMemberModel(
            uid: ownerUid,
            name: 'Raka (Owner)',
            colorIndex: 0,
            role: 'owner',
            joinedAt: DateTime.now(),
            lastReadAt: DateTime.now(),
          ),
          GroupMemberModel(
            uid: guestUid,
            name: 'Budi (Tamu)',
            colorIndex: 1,
            role: 'member',
            joinedAt: DateTime.now(),
            lastReadAt: DateTime.now(),
          ),
        ];

        final screens = <Widget>[
          const GroupWheelView(),
          const GroupDiceScreen(),
          const GroupCapsuleScreen(),
          const GroupEnvelopeScreen(),
          const GroupCoinScreen(),
        ];

        for (final screen in screens) {
          final router = GoRouter(
            initialLocation: '/game',
            routes: [
              GoRoute(
                path: '/game',
                builder: (_, _) => screen,
              ),
              GoRoute(
                path: '/catatan',
                builder: (_, _) => const Scaffold(body: Text('TAB CATATAN GRUP')),
              ),
            ],
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                sharedPreferencesProvider.overrideWithValue(prefs),
                groupAuthServiceProvider.overrideWithValue(authService),
                groupServiceProvider.overrideWithValue(groupService),
                groupGameServiceProvider.overrideWithValue(gameService),
                activeGroupIdProvider.overrideWith((ref) => testGid),
                activeGroupStreamProvider.overrideWith((ref) => Stream.value(activeGroup)),
                activeGroupMembersStreamProvider.overrideWith((ref) => Stream.value(members)),
                activeGroupNotesStreamProvider.overrideWith((ref) => Stream.value([])),
                unreadActivityCountProvider.overrideWithValue(0),
                appScopeProvider.overrideWith((ref) => AppScope.grup),
              ],
              child: MaterialApp.router(
                theme: AppTheme.lightTheme,
                routerConfig: router,
              ),
            ),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));

          expect(find.byType(GroupGoToNotesButton), findsOneWidget);
          expect(find.text('+ CATAT BELANJA / JAJAN'), findsOneWidget);

          await tester.ensureVisible(find.text('+ CATAT BELANJA / JAJAN'));
          await tester.tap(find.text('+ CATAT BELANJA / JAJAN'));
          await tester.pumpAndSettle();

          expect(find.text('TAB CATATAN GRUP'), findsOneWidget);
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      },
    );

    testWidgets(
      '6. Memutar roda langsung di GroupWheelView sebagai tamu menyimpan sesi ke DB & rollback bila ditolak server',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        server.groups[testGid]!['spin_policy'] = 'all';
        await switchUser(guestUid, 'Budi (Tamu)');
        final allowedGroup = GroupModel(
          id: testGid,
          name: 'Grup Ngedate',
          ownerUid: ownerUid,
          code: 'SYNC99',
          createdAt: DateTime.now(),
          playPolicy: 'all',
          lockPolicy: 'lock',
          pools: const {
            'wheel': [30000, 50000, 75000, 100000],
          },
        );
        await groupService.saveLocalGroup(allowedGroup);

        final members = [
          GroupMemberModel(
            uid: ownerUid,
            name: 'Raka (Owner)',
            colorIndex: 0,
            role: 'owner',
            joinedAt: DateTime.now(),
            lastReadAt: DateTime.now(),
          ),
          GroupMemberModel(
            uid: guestUid,
            name: 'Budi (Tamu)',
            colorIndex: 1,
            role: 'member',
            joinedAt: DateTime.now(),
            lastReadAt: DateTime.now(),
          ),
        ];

        // Kasus A: Server menolak (pemilik baru saja mengubah spin_policy ke 'owner') -> harus rollback!
        server.groups[testGid]!['spin_policy'] = 'owner';
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              groupAuthServiceProvider.overrideWithValue(authService),
              groupServiceProvider.overrideWithValue(groupService),
              groupGameServiceProvider.overrideWithValue(gameService),
              activeGroupIdProvider.overrideWith((ref) => testGid),
              activeGroupStreamProvider.overrideWith((ref) => Stream.value(allowedGroup)),
              activeGroupMembersStreamProvider.overrideWith((ref) => Stream.value(members)),
              activeGroupNotesStreamProvider.overrideWith((ref) => Stream.value([])),
              unreadActivityCountProvider.overrideWithValue(0),
              appScopeProvider.overrideWith((ref) => AppScope.grup),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const GroupWheelView(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        await tester.ensureVisible(find.text('PUTAR RODA'));
        await tester.pump();
        await tester.tap(find.text('PUTAR RODA'));
        await tester.pump();
        expect(find.text('MEMUTAR...'), findsOneWidget);
        for (var i = 0; i < 42; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.text('MEMUTAR...'), findsNothing);
        for (var i = 0; i < 40 && server.groupsGetCount == 0; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 25));
          });
        }
        await tester.pump(const Duration(milliseconds: 300));

        // Ditolak server: server benar-benar dicek, DB & state tetap kosong (tidak tampil sesi palsu)
        expect(server.groupsGetCount, greaterThanOrEqualTo(1));
        expect(server.groupsPatchCount, equals(0));
        expect(server.groups[testGid]!['active_session'], isNull);
        expect(groupService.getEffectiveActiveSession(testGid), isNull);
        expect(find.byType(GroupGoToNotesButton), findsNothing);

        // Kasus B: Server mengizinkan (spin_policy == 'all') -> tersimpan ke DB & langsung siap masuk Catatan
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        await prefs.remove('local_live_play_$testGid');
        server.groups[testGid]!['spin_policy'] = 'all';
        await groupService.saveLocalGroup(allowedGroup);
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              groupAuthServiceProvider.overrideWithValue(authService),
              groupServiceProvider.overrideWithValue(groupService),
              groupGameServiceProvider.overrideWithValue(gameService),
              activeGroupIdProvider.overrideWith((ref) => testGid),
              activeGroupStreamProvider.overrideWith((ref) => Stream.value(allowedGroup)),
              activeGroupMembersStreamProvider.overrideWith((ref) => Stream.value(members)),
              activeGroupNotesStreamProvider.overrideWith((ref) => Stream.value([])),
              unreadActivityCountProvider.overrideWithValue(0),
              appScopeProvider.overrideWith((ref) => AppScope.grup),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const GroupWheelView(),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        await tester.ensureVisible(find.text('PUTAR RODA'));
        await tester.pump();
        await tester.tap(find.text('PUTAR RODA'));
        await tester.pump();
        expect(find.text('MEMUTAR...'), findsOneWidget);
        for (var i = 0; i < 42; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(find.text('MEMUTAR...'), findsNothing);
        for (var i = 0;
            i < 60 &&
                (server.groups[testGid]!['active_session'] == null ||
                    server.events.isEmpty ||
                    server.sessions.isEmpty ||
                    find.byType(GroupGoToNotesButton).evaluate().isEmpty);
            i++) {
          await tester.pump(const Duration(milliseconds: 25));
          await tester.runAsync(() async {
            await Future<void>.delayed(const Duration(milliseconds: 25));
          });
        }
        await tester.pump(const Duration(milliseconds: 300));

        expect(server.groups[testGid]!['active_session'], isNotNull);
        expect(server.events, isNotEmpty);
        expect(server.sessions, isNotEmpty);
        final savedBudget =
            (server.groups[testGid]!['active_session'] as Map)['budget'] as int;
        expect([30000, 50000, 75000, 100000], contains(savedBudget));
        expect(
          groupService.getEffectiveActiveSession(testGid)?.budget,
          equals(savedBudget),
        );
        expect(find.byType(GroupGoToNotesButton), findsOneWidget);

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        groupService.dispose();
        await tester.runAsync(() async {
          try {
            await supabase.dispose();
          } catch (_) {}
        });
        await tester.pump(const Duration(seconds: 12));
      },
    );
  });
}
