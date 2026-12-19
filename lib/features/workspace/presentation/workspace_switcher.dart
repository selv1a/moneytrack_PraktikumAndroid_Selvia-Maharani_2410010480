import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../profile/presentation/auth_provider.dart';
import '../data/workspace_repository.dart';

/// Daftar workspace milik profil aktif.
final profileWorkspacesProvider =
    FutureProvider.autoDispose<List<Workspace>>((ref) async {
  final session = ref.watch(sessionProvider);
  final profile = session.activeProfile;
  if (profile == null) return const [];
  return ref.read(workspaceRepositoryProvider).forProfile(profile.id);
});

const _addValue = '__add__';

class WorkspaceSwitcher extends ConsumerWidget {
  const WorkspaceSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(sessionProvider).activeWorkspace;
    if (active == null) return const SizedBox.shrink();
    final list = ref.watch(profileWorkspacesProvider).valueOrNull ?? [active];

    return PopupMenuButton<String>(
      tooltip: 'Ganti workspace',
      onSelected: (value) async {
        if (value == _addValue) {
          await showDialog<void>(
            context: context,
            builder: (_) => const _AddWorkspaceDialog(),
          );
          return;
        }
        final ws = list.firstWhere((w) => w.id == value);
        await ref.read(authStateProvider.notifier).switchWorkspace(ws);
      },
      itemBuilder: (_) => [
        for (final ws in list)
          PopupMenuItem(
            value: ws.id,
            child: Row(
              children: [
                Icon(_iconFor(ws.type)),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(ws.name, overflow: TextOverflow.ellipsis),
                ),
                if (ws.id == active.id) ...[
                  const SizedBox(width: 12),
                  const Icon(Icons.check, size: 18),
                ],
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: _addValue,
          child: Row(
            children: [
              Icon(Icons.add),
              SizedBox(width: 8),
              Text('Tambah Workspace'),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Icon(_iconFor(active.type), size: 20),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Text(active.name, overflow: TextOverflow.ellipsis),
            ),
            const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  static IconData _iconFor(String type) =>
      type == 'family' ? Icons.family_restroom : Icons.person_outline;
}

class _AddWorkspaceDialog extends ConsumerStatefulWidget {
  const _AddWorkspaceDialog();

  @override
  ConsumerState<_AddWorkspaceDialog> createState() =>
      _AddWorkspaceDialogState();
}

class _AddWorkspaceDialogState extends ConsumerState<_AddWorkspaceDialog> {
  final _nameCtrl = TextEditingController();
  String _type = 'personal';
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_nameCtrl.text.trim().length < 2) {
      setState(() => _error = 'Minimal 2 karakter');
      return;
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(authStateProvider.notifier)
          .createWorkspaceAndSelect(name: _nameCtrl.text, type: _type);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Workspace'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameCtrl,
            autofocus: true,
            maxLength: 32,
            decoration: InputDecoration(
              labelText: 'Nama workspace',
              errorText: _error,
            ),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 12),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'personal', label: Text('Pribadi')),
              ButtonSegment(value: 'family', label: Text('Keluarga')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _saving ? null : _save,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
