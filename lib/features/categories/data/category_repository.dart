import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/database/seed.dart';

class CategoryException implements Exception {
  final String message;
  CategoryException(this.message);
  @override
  String toString() => message;
}

class CategoryRepository {
  final AppDatabase _db;
  CategoryRepository(this._db);

  /// Stream kategori per workspace, dipisah per type.
  Stream<List<Category>> watchByWorkspace(
    String workspaceId, {
    String? type,
  }) {
    final q = _db.select(_db.categories)
      ..where((t) => t.workspaceId.equals(workspaceId));
    if (type != null) {
      q.where((t) => t.type.equals(type));
    }
    q.orderBy([
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.name),
    ]);
    return q.watch();
  }

  Future<List<Category>> forWorkspace(
    String workspaceId, {
    String? type,
  }) async {
    // Lazy seed untuk workspace lama (dari P2)
    await ensureCategoriesSeeded(_db, workspaceId);

    final q = _db.select(_db.categories)
      ..where((t) => t.workspaceId.equals(workspaceId));
    if (type != null) {
      q.where((t) => t.type.equals(type));
    }
    q.orderBy([
      (t) => OrderingTerm.asc(t.sortOrder),
      (t) => OrderingTerm.asc(t.name),
    ]);
    return q.get();
  }

  Future<String> create({
    required String workspaceId,
    required String name,
    required String type,
    String? icon,
    int? color,
  }) async {
    if (name.trim().isEmpty) {
      throw CategoryException('Nama kategori tidak boleh kosong');
    }
    final id = const Uuid().v4();

    // Kategori baru ditaruh di paling bawah untuk type yang sama.
    final maxOrder = _db.categories.sortOrder.max();
    final row = await (_db.selectOnly(_db.categories)
          ..addColumns([maxOrder])
          ..where(_db.categories.workspaceId.equals(workspaceId) &
              _db.categories.type.equals(type)))
        .getSingle();
    final nextOrder = (row.read(maxOrder) ?? -1) + 1;

    await _db.into(_db.categories).insert(
          CategoriesCompanion.insert(
            id: id,
            workspaceId: workspaceId,
            name: name.trim(),
            type: type,
            icon: Value(icon),
            color: Value(color),
            isSystem: const Value(false),
            sortOrder: Value(nextOrder),
            createdAt: DateTime.now(),
          ),
        );
    return id;
  }

  Future<void> update({
    required String id,
    required String name,
    String? icon,
    int? color,
  }) async {
    final existing = await (_db.select(_db.categories)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) throw CategoryException('Kategori tidak ditemukan');
    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak bisa diubah');
    }
    await (_db.update(_db.categories)..where((t) => t.id.equals(id)))
        .write(CategoriesCompanion(
      name: Value(name.trim()),
      icon: Value(icon),
      color: Value(color),
    ));
  }

  /// Simpan urutan baru. [orderedIds] = id kategori dari atas ke bawah
  /// (untuk satu tab/type). Satu batch = atomik.
  ///
  /// Sengaja TIDAK memeriksa isSystem: mengubah urutan tidak mengubah
  /// identitas kategori, jadi kategori sistem boleh dipindah.
  Future<void> reorder(List<String> orderedIds) async {
    await _db.batch((b) {
      for (var i = 0; i < orderedIds.length; i++) {
        b.update(
          _db.categories,
          CategoriesCompanion(sortOrder: Value(i)),
          where: (t) => t.id.equals(orderedIds[i]),
        );
      }
    });
  }

  Future<void> delete(String id) async {
    final existing = await (_db.select(_db.categories)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (existing == null) return;
    if (existing.isSystem) {
      throw CategoryException('Kategori sistem tidak bisa dihapus');
    }
    await (_db.delete(_db.categories)..where((t) => t.id.equals(id))).go();
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.read(appDatabaseProvider));
});
