import 'package:flutter/material.dart';
import 'package:zoe_remind/core/theme/dimensions.dart';
import 'package:zoe_remind/core/theme/typography.dart';
import 'package:zoe_remind/core/widgets/zoe_button.dart';
import 'package:zoe_remind/core/widgets/zoe_chip.dart';
import 'package:zoe_remind/core/widgets/zoe_field.dart';
import 'package:zoe_remind/features/home/widgets/home_styles.dart';
import 'package:zoe_remind/features/notes/controllers/note_list_logic.dart';
import 'package:zoe_remind/features/notes/widgets/note_styles.dart';

/// Header na may gradient: "Notes" + sort + search.
/// Sumasampa sa likod ng status bar (gaya ng Home).
class NotesHeader extends StatelessWidget {
  final TextEditingController search;
  final VoidCallback onSortTap;

  const NotesHeader({super.key, required this.search, required this.onSortTap});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(ZoeSpace.screen, MediaQuery.paddingOf(context).top + 6, 12, 16),
        decoration: const BoxDecoration(gradient: NoteColors.headerGradient, borderRadius: ZoeRadius.header),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Notes', style: ZoeText.h1.copyWith(color: Colors.white)),
                  ),
                ),
                ZoeIconButton(
                  icon: Icons.sort_rounded,
                  label: 'Sort notes',
                  color: Colors.white,
                  fill: Colors.white.withValues(alpha: 0.2),
                  onTap: onSortTap,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 4),
              // Lalabas ang X kapag may na-type.
              child: ValueListenableBuilder<TextEditingValue>(
                valueListenable: search,
                builder: (context, value, _) => ZoeField.search(
                  controller: search,
                  hint: 'Search your notes…',
                  fill: NoteColors.searchFill,
                  trailing: value.text.isEmpty
                      ? null
                      : ZoePress(
                          label: 'Clear search',
                          onTap: search.clear,
                          child: SizedBox(
                            width: 40,
                            height: ZoeSize.search,
                            child: Icon(Icons.close_rounded, size: 18, color: HomeColors.inkSoft),
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      );
}

/// All / Pinned / From Zoe / Typed — kasya ang apat sa isang linya.
class NoteFilterChips extends StatelessWidget {
  final NoteFilter selected;
  final ValueChanged<NoteFilter> onChanged;

  const NoteFilterChips({super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) => ZoeChipRow(
        children: [
          for (final f in NoteFilter.values)
            ZoeChip(label: f.label, selected: f == selected, onTap: () => onChanged(f)),
        ],
      );
}