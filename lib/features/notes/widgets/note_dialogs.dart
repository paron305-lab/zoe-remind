import 'package:flutter/material.dart';
import 'package:zoe_remind/core/widgets/zoe_card.dart';
import 'package:zoe_remind/core/widgets/zoe_empty_state.dart';
import 'package:zoe_remind/core/widgets/zoe_row.dart';
import 'package:zoe_remind/core/widgets/zoe_sheet.dart';
import 'package:zoe_remind/database/models/note.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/notes/controllers/note_list_logic.dart';
import 'package:zoe_remind/features/notes/widgets/note_styles.dart';

enum NoteAction { pin, delete }

/// Long-press: Pin / Unpin · Delete.
Future<NoteAction?> showNoteActions(BuildContext context, Note note) => showZoeSheet<NoteAction>(
      context,
      title: note.title,
      builder: (ctx) => ZoeCardList(
        children: [
          ZoeRow(
            leading: ZoeIconBox(
              note.pinned ? Icons.star_rounded : Icons.star_border_rounded,
              color: NoteColors.amber,
              fill: HomeColors.amberLight,
            ),
            title: note.pinned ? 'Unpin' : 'Pin to top',
            onTap: () => Navigator.pop(ctx, NoteAction.pin),
          ),
          ZoeRow(
            leading: ZoeIconBox(Icons.delete_outline_rounded, color: HomeColors.coral, fill: HomeColors.coralLight),
            title: 'Delete',
            onTap: () => Navigator.pop(ctx, NoteAction.delete),
          ),
        ],
      ),
    );

/// Ayos ng listahan (yung button sa header).
Future<NoteSort?> showNoteSort(BuildContext context, NoteSort current) => showZoeSheet<NoteSort>(
      context,
      title: 'Sort by',
      builder: (ctx) => ZoeCardList(
        children: [
          for (final s in NoteSort.values)
            ZoeRow(
              title: s.label,
              trailing: s == current
                  ? Icon(Icons.check_rounded, size: 20, color: HomeColors.lavender, semanticLabel: 'Selected')
                  : null,
              onTap: () => Navigator.pop(ctx, s),
            ),
        ],
      ),
    );

/// Laging may tanong bago burahin.
Future<bool> confirmDeleteNote(BuildContext context, String title) => showZoeConfirm(
      context,
      title: 'Delete this note?',
      message: '"$title" will be removed. This can\'t be undone.',
      confirm: 'Delete',
      danger: true,
    );

/// Paglabas sa editor na may hindi pa nase-save.
Future<bool> confirmDiscardNote(BuildContext context) => showZoeConfirm(
      context,
      title: 'Discard changes?',
      message: "Your changes to this note haven't been saved.",
      cancel: 'Keep editing',
      confirm: 'Discard',
      danger: true,
    );

/// Mabait na mensahe kapag walang laman ang listahan.
class NotesEmptyState extends StatelessWidget {
  final NoteFilter filter;
  final bool searching;

  const NotesEmptyState({super.key, required this.filter, this.searching = false});

  (String, String) get _copy {
    if (searching) return ('No results', 'Try a different word or clear the search.');
    return switch (filter) {
      NoteFilter.all => ('No notes yet', 'Tell Zoe or tap + to write one.'),
      NoteFilter.pinned => ('Nothing pinned', 'Press and hold a note, then tap Pin to top.'),
      NoteFilter.fromZoe => ('No notes from Zoe yet', 'In chat, say "Save a note" and it will show up here.'),
      NoteFilter.typed => ('No typed notes yet', 'Tap + to write your first note.'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (title, body) = _copy;
    return ZoeEmptyState(title: title, body: body);
  }
}