import 'package:flutter_test/flutter_test.dart';
import 'package:zoe_remind/database/models/memory_item.dart';
import 'package:zoe_remind/database/models/plan.dart';
import 'package:zoe_remind/features/companion/models/mood_state.dart';
import 'package:zoe_remind/memory/companion_facts.dart';
import 'package:zoe_remind/rag/context_pack.dart';
import 'package:zoe_remind/rag/context_pack_builder.dart';

/// Takbuhin:  flutter test test/rag/context_pack_plans_test.dart
///
/// P4 — mga balak sa Context Pack (p1):
///   may kinalaman sa mensahe muna → kung wala, ang para ngayon / bukas →
///   OFF ang memory = wala → nauunang matanggal sa budget kaysa sa m1.
void main() {
  // Huwebes, Nov 26 2026, 9:00 AM.
  final now = DateTime(2026, 11, 26, 9, 0);

  Plan plan(int id, String text, String due,
          {String? time, PlanStatus status = PlanStatus.pending}) =>
      Plan(
        id: id,
        text: text,
        dueDate: due,
        dueTime: time,
        status: status,
        createdAt: DateTime(2026, 11, 25, 20, 0),
      );

  final store = plan(1, 'Gusto ko puntahan yung bagong store', '2026-11-27');
  final groceries = plan(2, 'I need to do groceries', '2026-11-26', time: '18:00');
  final later = plan(3, 'Bibili ako ng regalo para kay mama', '2026-12-05');

  group('pickPlan', () {
    test('may kinalaman sa mensahe → iyon (kahit hindi pinakamalapit)', () {
      final p = ContextPack.pickPlan('ano kayang meron sa bagong store', [groceries, store, later], now: now);
      expect(p, store);
    });

    test('walang kinalaman → ang para ngayon / bukas (pinakamalapit)', () {
      expect(ContextPack.pickPlan('kumusta?', [store, groceries, later], now: now), groceries);
    });

    test('malayo pa lahat at walang kinalaman → wala', () {
      expect(ContextPack.pickPlan('kumusta?', [later], now: now), isNull);
    });

    test('tapos / binura / lumipas na → hindi kasama', () {
      final done = plan(4, 'Mag-gym', '2026-11-26', status: PlanStatus.done);
      final old = plan(5, 'Mag-gym kahapon', '2026-11-25');
      expect(ContextPack.pickPlan('gym', [done, old], now: now), isNull);
    });
  });

  test('planText', () {
    expect(ContextPack.planText(groceries, now), 'plan · I need to do groceries · today 18:00');
    expect(ContextPack.planText(store, now), 'plan · Gusto ko puntahan yung bagong store · tomorrow');
  });

  group('build', () {
    test('p1 pagkatapos ng m, bago ang mood; may ref', () {
      final pack = ContextPack.build(
        'kumusta?',
        now: now,
        plans: [groceries],
        memories: [
          MemoryItem(
            id: 1,
            content: 'Tawagin akong AC',
            kind: FactKind.nickname,
            value: 'AC',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );
      expect(pack.ids, ['u', 'p1', 'mood']);
      expect(pack.fact('p1')!.text, 'plan · I need to do groceries · today 18:00');
      expect(pack.fact('p1')!.ref, 'plan#2');
    });

    test('OFF ang long-term memory → walang p1', () {
      final pack = ContextPack.build('kumusta?', now: now, plans: [groceries], memoryOn: false);
      expect(pack.fact('p1'), isNull);
    });

    test('budget: p1 ang natatanggal bago paikliin ang m1', () {
      final longMemory = 'Ayoko ng maagang meeting kasi ${'antok pa ako lagi sa umaga ' * 4}';
      final pack = ContextPack.build(
        'meeting',
        now: now,
        plans: [plan(9, 'Kailangan kong ihanda ang slides para sa meeting ${'at ang report ' * 4}', '2026-11-26')],
        memories: [MemoryItem(id: 3, content: longMemory, createdAt: now, updatedAt: now)],
        maxTokens: 50,
      );
      expect(pack.fact('p1'), isNull);
      expect(pack.fact('m1'), isNotNull);
      expect(pack.tokens, lessThanOrEqualTo(50));
    });
  });

  test('ContextPackBuilder: binabasa ang plans kapag ON lang', () async {
    var read = 0;
    ContextPackBuilder builder(bool on) => ContextPackBuilder(
          memoryOn: () async => on,
          memories: () async => const [],
          plans: () async {
            read++;
            return [groceries];
          },
          learned: () async => const {},
          search: (q) async => const [],
          zoeMood: () => MoodState.content,
          clock: () => now,
        );
    final on = await builder(true).build('kumusta?');
    expect(on.fact('p1'), isNotNull);
    final off = await builder(false).build('kumusta?');
    expect(off.fact('p1'), isNull);
    expect(read, 1);
  });
}