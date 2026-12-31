import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/foundation/idempotency_key.dart';
import '../../auth/application/auth_controller.dart';
import '../../catalog/application/catalog_providers.dart';
import '../../catalog/domain/catalog_item.dart';
import '../domain/scrapbook.dart';

/// Boards, notes and history of whoever is using the phone.
final scrapbookProvider = AsyncNotifierProvider<ScrapbookController, Scrapbook>(
  ScrapbookController.new,
);

/// Finds by product identifier: current where the catalogue still lists them,
/// otherwise as they looked when they were last met.
final knownFindsProvider = Provider<Map<String, CatalogItem>>((ref) {
  final kept = ref.watch(scrapbookProvider).asData?.value.kept;
  final catalog = ref.watch(approvedCatalogProvider).asData?.value;
  final saved = ref.watch(savedCatalogProvider).asData?.value;
  return {
    ...?kept,
    for (final find in [...?catalog, ...?saved]) find.id: find,
  };
});

/// Changes the scrapbook, which lives in the phone's own database.
class ScrapbookController extends AsyncNotifier<Scrapbook> {
  AppDatabase get _database => ref.read(appDatabaseProvider);

  /// The signed-in reader, or nothing for a guest.
  String get _owner => ref.read(authControllerProvider).asData?.value?.id ?? '';

  @override
  Future<Scrapbook> build() async {
    final owner = ref.watch(
      authControllerProvider.select((user) => user.asData?.value?.id ?? ''),
    );
    ref.listen(savedCatalogProvider, (_, saved) {
      unawaited(_keepNew(saved.asData?.value ?? const []));
    });
    if (owner.isNotEmpty) {
      await ref.watch(appDatabaseProvider).claimGuestScrapbook(owner);
    }
    return _read(owner);
  }

  Future<Scrapbook> _read(String owner) async {
    final database = _database;
    final rows = await database.readBoards(owner);
    final placed = await database.readBoardFinds([
      for (final row in rows) row.id,
    ]);
    return Scrapbook(
      boards: [
        for (final row in rows)
          Board(
            id: row.id,
            name: row.name,
            createdAt: row.createdAt,
            finds: [
              for (final find in placed)
                if (find.boardId == row.id) find.productId,
            ],
          ),
      ],
      notes: await database.readNotes(owner),
      opened: await database.readOpened(owner),
      kept: {
        for (final MapEntry(:key, :value)
            in (await database.readKeptFinds()).entries)
          key: ?_decode(value),
      },
    );
  }

  /// A find an older build wrote differently is skipped, not fatal.
  static CatalogItem? _decode(String payload) {
    try {
      return CatalogItem.fromJson(jsonDecode(payload) as Map<String, Object?>);
    } on Object {
      return null;
    }
  }

  /// Does [change], then shows what is stored.
  Future<void> _change(Future<void> Function(String owner) change) async {
    // The first read may still be handing a guest's boards to an account.
    await future;
    final owner = _owner;
    await change(owner);
    final next = await _read(owner);
    if (ref.mounted && owner == _owner) state = AsyncData(next);
  }

  Future<void> _keep(CatalogItem find) =>
      _database.keepFind(find.id, jsonEncode(find.timeless.toJson()));

  /// Remembers what saved finds look like, for when a listing is gone or the
  /// phone is offline.
  Future<void> _keepNew(List<CatalogItem> saved) async {
    final kept = (await future).kept;
    final fresh = [
      for (final find in saved)
        if (!kept.containsKey(find.id)) find,
    ];
    if (fresh.isEmpty) return;
    await _change((_) async {
      for (final find in fresh) {
        await _keep(find);
      }
    });
  }

  /// Notes that a find's page was opened.
  Future<void> opened(CatalogItem find) => _change((owner) async {
    await _keep(find);
    await _database.recordOpened(owner, find.id);
  });

  /// Forgets what was opened.
  Future<void> clearOpened() => _change(_database.clearOpened);

  /// Makes a board, with [first] already on it.
  Future<void> createBoard(String name, {CatalogItem? first}) =>
      _change((owner) async {
        final id = IdempotencyKey.create();
        await _database.putBoard(
          BoardRow(
            id: id,
            owner: owner,
            name: name,
            createdAt: DateTime.now().toUtc(),
          ),
        );
        if (first != null) await _place(id, first);
      });

  /// Gives a board another name.
  Future<void> renameBoard(Board board, String name) => _change(
    (owner) => _database.putBoard(
      BoardRow(
        id: board.id,
        owner: owner,
        name: name,
        createdAt: board.createdAt,
      ),
    ),
  );

  /// Removes a board. Its finds stay saved.
  Future<void> deleteBoard(Board board) =>
      _change((_) => _database.deleteBoard(board.id));

  /// Puts a deleted board back as it was.
  Future<void> restoreBoard(Board board) => _change((owner) async {
    await _database.putBoard(
      BoardRow(
        id: board.id,
        owner: owner,
        name: board.name,
        createdAt: board.createdAt,
      ),
    );
    await _placeInOrder(board.id, board.finds);
  });

  /// Puts a find on a board, or takes it off.
  Future<void> setOnBoard(Board board, CatalogItem find, {required bool on}) =>
      _change(
        (_) => on
            ? _place(board.id, find)
            : _database.takeOffBoard(board.id, find.id),
      );

  Future<void> _place(String boardId, CatalogItem find) async {
    await _keep(find);
    await _placeInOrder(boardId, [find.id]);
  }

  /// Rows are read newest first, so the first of [ids] gets the latest time.
  Future<void> _placeInOrder(String boardId, List<String> ids) async {
    final now = DateTime.now().toUtc();
    for (final (index, id) in ids.indexed) {
      await _database.putOnBoard(
        BoardFindRow(
          boardId: boardId,
          productId: id,
          addedAt: now.subtract(Duration(seconds: index)),
        ),
      );
    }
  }

  /// Writes the reader's private note, or removes it when it is blank.
  Future<void> setNote(CatalogItem find, String text) => _change((owner) async {
    await _keep(find);
    await _database.putNote(owner, find.id, text.trim());
  });
}
