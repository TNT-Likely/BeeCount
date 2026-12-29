import 'package:beecount_ui/beecount_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../models/note_history.dart';
import '../../../../services/data/note_history_service.dart';
import '../../../../styles/tokens.dart';
import '../../../../providers.dart';

/// 备注选择弹窗
/// 支持本地与共享账本分类标识，用于筛选历史备注。
class NotePickerDialog extends ConsumerStatefulWidget {
  final int ledgerId;
  final bool useV4;
  final int? categoryId; // 可选：本地分类ID
  final String? categorySyncId; // 可选：共享账本分类同步ID
  final ValueChanged<String> onNotePicked;

  const NotePickerDialog({
    super.key,
    required this.ledgerId,
    this.categoryId,
    this.useV4 = false,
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

    if (widget.useV4) {
      return BeeDialog(
          title: Text(l10n.appearanceNoteHistory),
          content: SizedBox(
              width: 320,
              child: ConstrainedBox(
                  constraints: BoxConstraints(
                      maxHeight:
                          BeeWindowScope.availableHeightOf(context) * .45),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _notes.isEmpty
                          ? BeeEmptyState(title: l10n.commonEmpty)
                          : SingleChildScrollView(
                              child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _notes
                                      .map((item) => ActionChip(
                                          label: Text(
                                              '${item.note} · ${item.usageCount}',
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis),
                                          side: BorderSide.none,
                                          backgroundColor:
                                              BeeCardTheme.of(context).soft,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                          onPressed: () {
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
    return AlertDialog(
      backgroundColor: BeeTokens.surfaceElevated(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      content: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: BeeWindowScope.availableHeightOf(context) * 0.5,
          maxWidth: BeeWindowScope.availableWidthOf(context) * 0.85,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题
            Text(
              l10n.appearanceNoteHistory,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: BeeTokens.textPrimary(context)),
            ),
            const SizedBox(height: 12),
            // 备注列表
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              )
            else if (_notes.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  l10n.commonEmpty,
                  style: TextStyle(color: BeeTokens.textSecondary(context)),
                ),
              )
            else
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _notes.map((item) {
                      return InkWell(
                        onTap: () {
                          widget.onNotePicked(item.note);
                          Navigator.pop(context);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: BeeTokens.surfaceChip(context),
                            borderRadius: BorderRadius.circular(16),
                            border: BeeTokens.isDark(context)
                                ? Border.all(color: BeeTokens.border(context))
                                : null,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.note,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: BeeTokens.textSecondary(context),
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${item.usageCount}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            // 关闭按钮
            FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(l10n.commonClose),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
