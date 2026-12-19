import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';
import '../../../core/database/app_database.dart';
import '../../../shared/presentation/empty_state.dart';
import '../data/category_repository.dart';
import '../domain/category_colors.dart';
import '../domain/category_icons.dart';
import '../domain/category_kind.dart';
import 'category_provider.dart';

class CategoryListScreen extends ConsumerStatefulWidget {
  const CategoryListScreen({super.key});

  @override
  ConsumerState<CategoryListScreen> createState() =>
      _CategoryListScreenState();
}

class _CategoryListScreenState extends ConsumerState<CategoryListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori'),
        bottom: TabBar(
          controller: _tab,
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Kelola Tag',
            icon: const Icon(Icons.label_outline),
            onPressed: () => context.push(Routes.tags),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final type =
              _tab.index == 0 ? CategoryKind.expense : CategoryKind.income;
          context.push('${Routes.categories}/new?type=$type');
        },
        icon: const Icon(Icons.add),
        label: const Text('Kategori Baru'),
      ),
      body: TabBarView(
        controller: _tab,
        children: const [
          _CategoryTab(type: CategoryKind.expense),
          _CategoryTab(type: CategoryKind.income),
        ],
      ),
    );
  }
}

class _CategoryTab extends ConsumerWidget {
  final String type;
  const _CategoryTab({required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(categoriesProvider(type));

    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (list) {
        if (list.isEmpty) {
          return const EmptyState(
            icon: Icons.category_outlined,
            title: 'Belum ada kategori',
          );
        }
        return _ReorderableCategoryList(categories: list);
      },
    );
  }
}

/// Daftar kategori yang bisa diurutkan dengan drag & drop.
///
/// Menyimpan salinan lokal [_items] supaya item langsung pindah saat
/// di-drop (optimistic UI). Setelah DB selesai update, stream mengirim
/// data baru dan salinan lokal disinkronkan lagi.
class _ReorderableCategoryList extends ConsumerStatefulWidget {
  final List<Category> categories;
  const _ReorderableCategoryList({required this.categories});

  @override
  ConsumerState<_ReorderableCategoryList> createState() =>
      _ReorderableCategoryListState();
}

class _ReorderableCategoryListState
    extends ConsumerState<_ReorderableCategoryList> {
  late List<Category> _items;

  @override
  void initState() {
    super.initState();
    _items = List.of(widget.categories);
  }

  @override
  void didUpdateWidget(covariant _ReorderableCategoryList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _items = List.of(widget.categories);
  }

  Future<void> _onReorder(int oldIndex, int newIndex) async {
    // ReorderableListView memberi newIndex sebelum item dicabut.
    if (newIndex > oldIndex) newIndex -= 1;
    if (newIndex == oldIndex) return;

    setState(() {
      final moved = _items.removeAt(oldIndex);
      _items.insert(newIndex, moved);
    });

    try {
      await ref
          .read(categoryRepositoryProvider)
          .reorder(_items.map((c) => c.id).toList());
    } catch (e) {
      if (!mounted) return;
      // Gagal simpan: kembalikan urutan dari DB.
      setState(() => _items = List.of(widget.categories));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan urutan: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
      buildDefaultDragHandles: false,
      itemCount: _items.length,
      onReorder: _onReorder,
      header: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          'Tahan dan geser ikon ≡ untuk mengubah urutan.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
      itemBuilder: (context, i) {
        final category = _items[i];
        return Padding(
          key: ValueKey(category.id),
          padding: const EdgeInsets.only(bottom: 8),
          child: _CategoryTile(category: category, index: i),
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final int index;
  const _CategoryTile({required this.category, required this.index});

  @override
  Widget build(BuildContext context) {
    final color = CategoryColors.fromValue(category.color);
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        onTap: category.isSystem
            ? null
            : () => context.push('${Routes.categories}/${category.id}/edit'),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            CategoryIcons.fromName(category.icon),
            color: color,
            size: 20,
          ),
        ),
        title: Text(category.name),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            category.isSystem
                ? Chip(
                    label: const Text('Sistem', style: TextStyle(fontSize: 11)),
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    padding: EdgeInsets.zero,
                  )
                : const Icon(Icons.chevron_right),
            const SizedBox(width: 4),
            ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(Icons.drag_handle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
