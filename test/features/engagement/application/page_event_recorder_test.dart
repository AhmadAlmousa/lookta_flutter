import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/engagement/application/page_event_providers.dart';
import 'package:lookta/features/engagement/data/page_event_repository.dart';
import 'package:lookta/features/engagement/domain/page_event.dart';

const _session = '20000000-0000-4000-8000-000000000002';
const _curator = '10000000-0000-4000-8000-000000000003';

void main() {
  late AppDatabase database;
  late List<PageEvent> sent;
  late Set<String> visited;

  PageEventRecorder recorderFor({bool isSignedIn = false}) {
    return PageEventRecorder(
      repository: PageEventRepository(database, (event) async {
        sent.add(event);
        return true;
      }),
      isSignedIn: isSignedIn,
      readAnonymousSession: () async => _session,
      visitedPages: visited,
    );
  }

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    sent = <PageEvent>[];
    visited = <String>{};
  });
  tearDown(() => database.close());

  test('a public surface is counted once per app session', () async {
    final recorder = recorderFor();

    await recorder.recordLocation('/likes');
    await recorder.recordLocation('/likes');

    check(sent.map((event) => event.kind)).deepEquals([PageKind.likes]);
  });

  test('a rebuilt page is the same visit', () async {
    // A locale change and a theme change both rebuild the recorder, so the
    // recorder is rebuilt here too and must still recognise the visit.
    await recorderFor().recordLocation('/browse');
    await recorderFor().recordLocation('/browse');

    check(sent).length.equals(1);
  });

  test('two records on the same surface are two visits', () async {
    final recorder = recorderFor();

    await recorder.recordLocation('/creator/$_curator');
    await recorder.recordLocation(
      '/creator/40000000-0000-4000-8000-000000000004',
    );

    check(sent).length.equals(2);
    check(sent.first.entityId).equals(_curator);
  });

  test('the workspace and the console are never counted', () async {
    final recorder = recorderFor();

    for (final location in <String>[
      '/admin',
      '/admin/engagement',
      '/curator',
      '/curator/campaigns',
      '/login',
      '/account',
    ]) {
      await recorder.recordLocation(location);
    }

    check(sent).isEmpty();
  });

  test('a guest visit carries the shared anonymous session', () async {
    await recorderFor().recordLocation('/');

    check(sent.single.anonymousSessionId).equals(_session);
  });

  test('a signed-in visit carries no anonymous session', () async {
    await recorderFor(isSignedIn: true).recordLocation('/');

    check(sent.single.anonymousSessionId).isNull();
  });
}
