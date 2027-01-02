import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/note_history.dart';
import '../../../../services/data/note_history_service.dart';
import '../../../../providers.dart';

/// 备注选择弹窗
/// 支持本地与共享账本分类标识，用于筛选历史备注。
class NotePickerDialog extends ConsumerStatefulWidget {
  final int ledgerId;
  final int? categoryId; // 可选：本地分类ID
  final String? categorySyncId; // 可选：共享账本分类同步ID
  final ValueChanged<String> onNotePicked;

  const NotePickerDialog({
    super.key,
    required this.ledgerId,
    this.categoryId,
    this.categorySyncId,
    required this.onNotePicked,
  });

  @override
  ConsumerState<NotePickerDialog> createState() => _NotePickerDialogState();
}

class _NotePickerDialogState extends ConsumerState<NotePickerDialog> {
  List<NoteHistoryEntry> _notes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    try {
      final repo = ref.read(repositoryProvider);
      final notes = await NoteHistoryService.getHistoryNotes(
        repository: repo,
        ledgerId: widget.ledgerId,
        scope: ref.read(noteHistoryScopeProvider),
        sort: ref.read(noteHistorySortProvider),
        categoryId: widget.categoryId,
        categorySyncId: widget.categorySyncId,
        limit: ref.read(noteHistoryLimitProvider),
      );
      if (!mounted) return;
      setState(() {
        _notes = notes;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return BeeDialog(
        title: Text(l10n.appearanceNoteHistory),
        content: SizedBox(
            width: 320,
            child: ConstrainedBox(
                constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .45),
                child: _isLoading
                    ? const Center(child: BeeProgress.bar())
                    : _notes.isEmpty
                        ? BeeEmptyState(title: l10n.commonEmpty)
                        : SingleChildScrollView(
                            child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _notes
                                    .map((item) => BeeChoiceChip(
                                        label:
                                            '${item.note} · ${item.usageCount}',
                                        compact: true,
                                        selected: false,
                                        onSelected: (_) {
                                          widget.onNotePicked(item.note);
                                          Navigator.pop(context);
                                        }))
                                    .toList())))),
        actions: [
          BeeButton(
              label: l10n.commonClose,
              kind: BeeButtonKind.secondary,
              onPressed: () => Navigator.pop(context))
        ]);
  }
}
