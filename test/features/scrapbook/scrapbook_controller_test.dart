import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/features/auth/application/auth_controller.dart';
import 'package:lookta/features/auth/domain/app_user.dart';
import 'package:lookta/features/catalog/application/catalog_providers.dart';
import 'package:lookta/features/catalog/data/demo_catalog_repository.dart';
import 'package:lookta/features/scrapbook/application/scrapbook_providers.dart';
import 'package:lookta/features/scrapbook/application/taste_provider.dart';
import 'package:lookta/features/scrapbook/domain/scrapbook.dart';

final _signedIn = NotifierProvider<_SignedIn, String?>(_SignedIn.new);

class _SignedIn extends Notifier<String?> {
  @override
  String? build() => null;

  void as(String? id) => state = id;
}

class _Auth extends AuthController {
  @override
  AppUser? build() => switch (ref.watch(_signedIn)) {
    final id? => AppUser(id: id, email: '$id@lookta.test'),
    null => null,
  };
}

void main() {
  final [lamp, headphones, ...] = DemoCatalogRepository.fixtureProducts;
  late AppDatabase database;
  late ProviderContainer container;

  ProviderContainer open() => ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      authControllerProvider.overrideWith(_Auth.new),
      savedCatalogProvider.overrideWith((ref) async => const []),
    ],
  )..listen(scrapbookProvider, (_, _) {});

  Future<Scrapbook> read() => container.read(scrapbookProvider.future);
  ScrapbookController change() => container.read(scrapbookProvider.notifier);

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    container = open();
  });

  tearDown(() async {
    await read();
    container.dispose();
    await database.close();
  });

  test('boards, notes and history outlive the app', () async {
    await change().createBoard('Reading corner', first: lamp);
    await change().setNote(lamp, '  For the bedside  ');
    await change().opened(headphones);
    container.dispose();
    container = open();

    final book = await read();
    check(book.boards.single)
      ..has('name', (board) => board.name).equals('Reading corner')
      ..has('finds', (board) => board.finds).deepEquals([lamp.id]);
    check(book.notes).deepEquals({lamp.id: 'For the bedside'});
    check(book.opened).deepEquals([headphones.id]);
  });

  test('a kept find has its name but no price to go stale', () async {
    await change().createBoard('Lights', first: lamp);

    final kept = (await read()).kept[lamp.id]!;
    check(kept.titleEn).equals(lamp.titleEn);
    check(kept.priceMinorUnits).isNull;
    check(kept.thirtyDayOrders).isNull;
    check(kept.positiveFeedback).isNull;
  });

  test('the newest find on a board comes first, and can come off', () async {
    await change().createBoard('Desk', first: lamp);
    final board = (await read()).boards.single;
    await change().setOnBoard(board, headphones, on: true);
    check(
      (await read()).boards.single.finds,
    ).unorderedEquals([lamp.id, headphones.id]);

    await change().setOnBoard(board, lamp, on: false);
    check((await read()).boards.single.finds).deepEquals([headphones.id]);
  });

  test('a deleted board comes back as it was', () async {
    await change().createBoard('Desk', first: lamp);
    await change().setOnBoard(
      (await read()).boards.single,
      headphones,
      on: true,
    );
    final board = (await read()).boards.single;

    await change().deleteBoard(board);
    check((await read()).boards).isEmpty;

    await change().restoreBoard(board);
    check((await read()).boards.single)
      ..has('name', (board) => board.name).equals('Desk')
      ..has('finds', (board) => board.finds).deepEquals(board.finds);
  });

  test('an emptied note is gone', () async {
    await change().setNote(lamp, 'Maybe');
    await change().setNote(lamp, '   ');
    check((await read()).notes).isEmpty;
  });

  test(
    'a guest’s scrapbook goes to who signs in, and to no one else',
    () async {
      await change().createBoard('Mine', first: lamp);
      await change().setNote(lamp, 'Private');
      await change().opened(lamp);

      container.read(_signedIn.notifier).as('first');
      check((await read()).boards.single.name).equals('Mine');
      check((await read()).notes).deepEquals({lamp.id: 'Private'});

      container.read(_signedIn.notifier).as('second');
      final other = await read();
      check(other.boards).isEmpty;
      check(other.notes).isEmpty;
      check(other.opened).isEmpty;

      container.read(_signedIn.notifier).as(null);
      check((await read()).boards).isEmpty;
    },
  );

  test('history keeps the latest dozen', () async {
    for (var at = 0; at < 15; at++) {
      await database.recordOpened('', 'find-$at');
    }
    check(await database.readOpened('')).length.equals(AppDatabase.openedLimit);
  });

  test('interests and passes are remembered', () async {
    final taste = container.read(tasteProvider.notifier);
    await taste.toggleInterest('audio');
    await taste.toggleInterest('light');
    await taste.toggleInterest('audio');
    await taste.setPassed(lamp.id, passed: true);
    await taste.setPersonal(on: false);
    container.dispose();
    container = open();

    final restored = await container.read(tasteProvider.future);
    check(restored.interests).deepEquals({'light'});
    check(restored.passed).deepEquals([lamp.id]);
    check(restored.personal).isFalse;
  });
}
