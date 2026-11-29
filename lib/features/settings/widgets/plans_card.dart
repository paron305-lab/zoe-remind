import 'package:flutter/material.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/database/repositories/plan_repository.dart';

/// Developer › "Plans (P2–P4)": lahat ng balak na kusang natandaan ni Zoe
/// sa usapan — kailan, estado (pending / snoozed / nudged / done / dismissed /
/// converted) — at pwedeng burahin isa-isa.
///
/// Ang mga buhay pa (pending / snoozed / nudged) ang ipinapaalala sa chat (P3)
/// at isinasama sa Context Pack bilang p1 (P4).
class PlansCard extends StatefulWidget {
  const PlansCard({super.key});

  @override
  State<PlansCard> createState() => _PlansCardState();
}

class _PlansCardState extends State<PlansCard> {
  static const _lavender = Color(0xFF8B7FE0);
  static const _mint = Color(0xFF3FBE93);
  static const _coral = Color(0xFFF0768E);

  final _repo = PlanRepository();
  List<Plan>? _plans;
  String? _error;

  @override
  void initState() {
    super.initState();
    PlanRepository.changes.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    PlanRepository.changes.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final all = await _repo.all();
      if (!mounted) return;
      setState(() {
        _plans = all;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = '$e');
    }
  }

  Future<void> _delete(Plan p) async {
    final id = p.id;
    if (id == null) return;
    try {
      await _repo.delete(id);
    } catch (e) {
      debugPrint('Deleting plan failed: $e');
    }
  }

  static String _emoji(PlanStatus s) => switch (s) {
        PlanStatus.pending => '🕒',
        PlanStatus.snoozed => '⏳',
        PlanStatus.nudged => '💬',
        PlanStatus.done => '✅',
        PlanStatus.dismissed => '✖',
        PlanStatus.converted => '⏰',
      };

  @override
  Widget build(BuildContext context) {
    final plans = _plans;
    final active = plans?.where((p) => p.status.isActive).length ?? 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Mga balak na natandaan', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                IconButton(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded, color: _lavender),
                ),
              ],
            ),
            if (_error != null)
              Text('⚠️ $_error', style: const TextStyle(color: _coral, fontSize: 12))
            else if (plans == null)
              const Text('checking…', style: TextStyle(fontSize: 12))
            else if (plans.isEmpty)
              const Text(
                'Wala pa. Subukan sa chat: "gusto ko puntahan yung bagong store bukas".',
                style: TextStyle(fontSize: 12),
              )
            else ...[
              Text(
                '${plans.length} lahat · $active buhay pa (ipapaalala / nasa Context Pack)',
                style: const TextStyle(fontSize: 12, color: _mint, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              for (final p in plans)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_emoji(p.status)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${p.text}\n${p.dueDate}${p.dueTime == null ? '' : ' ${p.dueTime}'}'
                          ' · ${p.status.name}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Burahin',
                        onPressed: () => _delete(p),
                        icon: const Icon(Icons.delete_outline_rounded, size: 18, color: _coral),
                      ),
                    ],
                  ),
                ),
            ],
            const SizedBox(height: 4),
            const Text(
              'Kusang sine-save kapag may balak + kailan sa usapan (ON ang long-term memory). '
              'Nabubura 7 araw pagkatapos ng araw ng balak, at sa "Burahin lahat".',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}