import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:local_auth/local_auth.dart';
import 'package:milky_way/security/device_gate.dart';

void main() {
  Widget gate(Future<bool> Function() auth, Future<void> Function() init) =>
      DeviceGate(
        authenticate: auth,
        initialize: init,
        child: const MaterialApp(
          home: Scaffold(
            body: TextField(
              decoration: InputDecoration(labelText: 'Private order'),
            ),
          ),
        ),
      );
  Future<void> lifecycle(WidgetTester t, AppLifecycleState state) async {
    t.binding.handleAppLifecycleStateChanged(state);
    await t.pump();
  }

  testWidgets(
    'cancel keeps database closed, retry prompts once and opens shop',
    (t) async {
      var prompts = 0, opens = 0;
      final response = Completer<bool>();
      await t.pumpWidget(
        gate(() async => ++prompts == 1 ? false : response.future, () async {
          opens++;
        }),
      );
      await t.pumpAndSettle();
      expect(opens, 0);
      expect(find.text('Private order', skipOffstage: false), findsNothing);
      await t.tap(find.text('Unlock Milky Way'));
      await t.tap(find.text('Unlock Milky Way'));
      expect(prompts, 2);
      response.complete(true);
      await t.pumpAndSettle();
      expect(opens, 1);
      expect(find.text('Private order'), findsOneWidget);
    },
  );

  testWidgets('background shields the order, reauth preserves unsaved input', (
    t,
  ) async {
    var opens = 0, prompts = 0;
    await t.pumpWidget(
      gate(() async => ++prompts != 2, () async {
        opens++;
      }),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '42.5');
    await lifecycle(t, AppLifecycleState.inactive);
    await lifecycle(t, AppLifecycleState.hidden);
    await lifecycle(t, AppLifecycleState.paused);
    expect(find.text('42.5'), findsNothing);
    await lifecycle(t, AppLifecycleState.hidden);
    await lifecycle(t, AppLifecycleState.inactive);
    await lifecycle(t, AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(prompts, 2);
    expect(find.text('42.5'), findsNothing);
    await t.tap(find.text('Unlock Milky Way'));
    await t.pumpAndSettle();
    expect(find.text('42.5'), findsOneWidget);
    expect(opens, 1);
  });

  testWidgets('missing screen lock has no bypass', (t) async {
    await t.pumpWidget(
      gate(
        () async => throw const LocalAuthException(
          code: LocalAuthExceptionCode.noCredentialsSet,
        ),
        () async => fail('must not open database'),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('Set a screen lock'), findsOneWidget);
    expect(find.text('Private order', skipOffstage: false), findsNothing);
  });

  testWidgets('a result received in the background cannot unlock on resume', (
    t,
  ) async {
    final pending = Completer<bool>();
    int prompts = 0;
    await t.pumpWidget(
      gate(
        () async => ++prompts == 1 ? pending.future : false,
        () async => fail('unexpected database access'),
      ),
    );
    await lifecycle(t, AppLifecycleState.hidden);
    pending.complete(true);
    await t.pump();
    await lifecycle(t, AppLifecycleState.resumed);
    await t.pumpAndSettle();
    expect(prompts, 2);
    expect(find.text('Private order', skipOffstage: false), findsNothing);
  });
}
