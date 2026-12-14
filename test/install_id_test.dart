import 'dart:math';

import 'package:chess_puzzle_app/backend/analytics.dart';
import 'package:chess_puzzle_app/backend/install_id.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Records what would have been sent to Supabase.
class _Recorder {
  final calls = <Map<String, dynamic>>[];

  Future<void> call(String name, Map<String, dynamic> params) async {
    calls.add({'rpc': name, ...params});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late InstallId saved;

  setUp(() => saved = InstallId.instance);
  tearDown(() => InstallId.instance = saved);

  Future<InstallId> loaded({Map<String, Object> store = const {}}) async {
    SharedPreferences.setMockInitialValues(store);
    final id = InstallId(preferences: await SharedPreferences.getInstance());
    await id.load();
    return id;
  }

  test('the first run makes a version 4 uuid', () async {
    final id = await loaded();
    expect(id.value, isNotNull);
    expect(
        id.value,
        matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}'
            r'-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
  });

  test('the id survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final store = await SharedPreferences.getInstance();

    final first = InstallId(preferences: store);
    await first.load();
    final second = InstallId(preferences: store);
    await second.load();

    expect(second.value, first.value);
  });

  test('two installs are told apart', () async {
    final a = await loaded();
    final b = await loaded();
    expect(a.value, isNot(b.value));
  });

  // A value left by something else, or by a future version that changes the
  // format, must not be sent to a uuid column.
  test('a stored value that is not a uuid is replaced', () async {
    final id = await loaded(store: {InstallId.key: 'not-a-uuid'});
    expect(id.value, isNot('not-a-uuid'));
    expect(id.value, isNotNull);
  });

  test('a device that cannot keep preferences still has no id, not a crash',
      () async {
    final id = InstallId(preferences: null, random: Random(1));
    // No binding for the platform channel is the failure being exercised.
    SharedPreferences.setMockInitialValues({});
    await id.load();
    expect(id.value, isNotNull);
  });

  test('an event carries the install id once one is loaded', () async {
    final id = await loaded();
    InstallId.instance = id;

    final sent = _Recorder();
    await AnalyticsService(request: sent.call).record(AnalyticsEvent.appOpened);

    expect(sent.calls.single['p_install_id'], id.value);
  });

  // An id that never loaded must not become the string "null" or an empty
  // uuid; the column is better off null.
  test('an event omits the install id when there is none', () async {
    InstallId.instance = InstallId(preferences: null);

    final sent = _Recorder();
    await AnalyticsService(request: sent.call).record(AnalyticsEvent.appOpened);

    expect(sent.calls.single.containsKey('p_install_id'), isFalse);
  });
}
