import 'package:drift/drift.dart';

part 'database.g.dart';

class Walks extends Table {
  TextColumn get id => text()();
  TextColumn get area => text()();
  IntColumn get start => integer()();
  IntColumn get duration => integer()();
  IntColumn get distance => integer()();
  IntColumn get gaps => integer()();
  IntColumn get uncertain => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

// Sequence preserves repetitions. Distinct edge IDs are computed per area.
class Steps extends Table {
  TextColumn get walk =>
      text().references(Walks, #id, onDelete: KeyAction.cascade)();
  IntColumn get sequence => integer()();
  TextColumn get edge => text()();
  @override
  Set<Column> get primaryKey => {walk, sequence};
}

class Preferences extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(tables: [Walks, Steps, Preferences])
class WalkDatabase extends _$WalkDatabase {
  WalkDatabase(super.executor);
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) => throw StateError('Unknown schema $from → $to'),
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
