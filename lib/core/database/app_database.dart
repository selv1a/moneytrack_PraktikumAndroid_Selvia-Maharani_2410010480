import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/accounts.dart';
import 'tables/app_profiles.dart';
import 'tables/categories.dart';
import 'tables/tags.dart';
import 'tables/workspaces.dart';
import 'tables/workspace_members.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [
  AppProfiles,
  Workspaces,
  WorkspaceMembers,
  Accounts,
  Categories,
  Tags,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(workspaceMembers);
          }
          if (from < 3) {
            await m.createTable(accounts);
            await m.createTable(categories);
            await m.createTable(tags);
            // Workspace lama (dari P2) di-seed kategorinya secara LAZY
            // lewat CategoryRepository.forWorkspace.
          }
          // pertemuan 4: if (from < 4) { ... }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'moneytrack',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}