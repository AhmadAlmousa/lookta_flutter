import 'package:checks/checks.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lookta/core/database/app_database.dart';
import 'package:lookta/core/navigation/internal_destination.dart';
import 'package:lookta/core/navigation/pending_destination_repository.dart';

void main() {
  group('PendingDestinationRepository', () {
    late AppDatabase database;
    late PendingDestinationRepository repository;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      repository = PendingDestinationRepository(database);
    });

    tearDown(() => database.close());

    test('retains only validated internal destinations', () async {
      await repository.save('/product/quiet-lamp?source=share');
      check(await repository.read()).equals('/product/quiet-lamp?source=share');

      await repository.save('https://outside.example/path');
      check(await repository.read()).equals('/product/quiet-lamp?source=share');

      await repository.clear();
      check(await repository.read()).isNull();
    });
  });

  test('destination validation rejects authority and non-path inputs', () {
    check(validInternalDestination('/search?q=lamp')).equals('/search?q=lamp');
    check(validInternalDestination('//outside.example')).isNull();
    check(validInternalDestination('product/quiet-lamp')).isNull();
    check(validInternalDestination('https://outside.example')).isNull();
  });
}
