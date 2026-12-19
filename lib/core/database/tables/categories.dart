import 'package:drift/drift.dart';

/// Kategori transaksi.
/// Blueprint §9: id, workspace_id, name, type, icon, color, is_system.
///
/// - type: 'income' | 'expense'
/// - icon: nama icon (dipetakan via `CategoryIcons.fromName`)
/// - color: ARGB int
/// - is_system: true → tidak bisa dihapus (Makan, Gaji, dll.)
/// - sort_order: urutan tampil (kecil = di atas). Ditambah di schema v4.
class Categories extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text().withLength(min: 1, max: 64)();
  TextColumn get type => text()();
  TextColumn get icon => text().nullable()();
  IntColumn get color => integer().nullable()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
