# ZoeHope — source ng mga linya ni Zoe

Dito nakatira ang **source** ng ZoeHope. Hindi ito kasama sa app. Ang app ay
`assets/zoe_hope.db` lang ang binabasa, na ginagawa ng `tool/hope/build_hope_db.py`.

```
assets_src/hope/
  gold/gold.json            402 aprubadong linya (H0) — ang "totoong Zoe"
  english/<pack>.json       packs, English
  tagalog/<pack>.json       packs, Tagalog
  both/<pack>.json          packs, Taglish
  phrases/<pack>.json       phrase bank: paano sinasabi ng USER ang bawat topic
```

## Paano mag-build

Mula sa project root:

```
python tool/hope/gen_wave1.py        # (Wave 1) ginagawa ulit ang wave1_* packs + phrases
python tool/hope/check_hope.py       # patakaran ng Character Bible (opsyonal, kasama na sa build)
python tool/hope/build_hope_db.py    # check_hope → assets/zoe_hope.db + zoe_hope_meta.json
```

Kapag may **ERROR** ang check_hope, hindi gagawin ang db. Ang Level 3 pack
(`assets/prompts/companion_lines.json`) ay kasama sa db bilang section `level3`,
pero ang mga lumang tama niya ay binibilang lang (LEGACY), hindi humaharang.

## Anyo ng pack

Isang file = isang pack sa isang wika. Ang pangalan ng file = `pack`, ang
folder = `lang`.

```json
{
  "pack": "wave1_overwhelmed",
  "version": 1,
  "wave": 1,
  "lang": "tagalog",
  "lines": [
    {
      "id": "w1.overwhelmed.ack.tl.default.01",
      "section": "topic",
      "slot": "overwhelmed.ack",
      "topic": "overwhelmed",
      "step": "ack",
      "user_tone": "stressed",
      "zoe_mood": "gentle",
      "style": "default",
      "lang": "tagalog",
      "humor": null,
      "action": null,
      "user": null,
      "zoe": "Ang dami nga. Kaya pala parang ang bigat.",
      "reviewed": false
    }
  ]
}
```

| Field | Laman |
|---|---|
| `id` | natatangi (sa db: hash ng section/slot/lang/style/text, kaya stable kahit magpalit ng ayos) |
| `section` | `topic` · `mood` · `reaction` · `smalltalk` · `humor` · `daily` · `boundary` |
| `slot` | sa `topic`: `<topic>.<step>` (hal. `overwhelmed.ack`) |
| `topic` / `step` | sa `topic` lang. Steps: `ack` `ask` `listen` `advice` `lighten` `action_offer` `close` |
| `user_tone` | `neutral` `happy` `tired` `stressed` `sad` `upset` `worried` |
| `zoe_mood` | `content` `sleepy` `happy` `proud` `focused` `gentle` `sorry` |
| `style` | `default` · `diretso` · `malambing` |
| `lang` | `english` · `tagalog` · `both` (Taglish) |
| `humor` | `null` · `corny_hugot` · `teasing` · `wholesome` · `dry` |
| `action` | `action_offer` lang (para sa H3): `task` · `reminder` · `steps` · `save_win` · `rest` · `break` (pwedeng `task|steps`) |
| `user` | halimbawang sinabi ng user (opsyonal) |
| `zoe` | ang linya. Variables: `{name}`, `{item}` lang |
| `reviewed` | `true` kapag aprubado na ni AC |

### Ang 7 steps ng isang topic

| Step | Ginagawa ni Zoe |
|---|---|
| `ack` | kinikilala ang nararamdaman (walang payo pa) |
| `ask` | 3 pagpipilian, laging ganito ang ayos: **makinig · tulong/tip · pampagaan** |
| `listen` | nakikinig, nagtatanong nang malumanay |
| `advice` | isang maliit na hakbang |
| `lighten` | biro ayon sa tono (tingnan ang Character Bible §3) |
| `action_offer` | inaalok ang gawain ng app (task, reminder, hatiin sa steps…) |
| `close` | magaang pagtatapos |

## Phrase bank

```json
{ "pack": "wave1", "topics": { "overwhelmed": { "english": ["..."], "tagalog": ["..."], "both": ["..."] } } }
```

Paano sinasabi ng tao ang topic. Napupunta sa table `phrases` (+ FTS4) ng db,
at gagamitin sa tests ng TopicDetector sa H2.

## Patakaran (check_hope)

Galing sa `claude/zoe-character-bible.md`: max 30 salita (diretso 14), max isang
tanong, max 1 emoji mula sa palette 💜 ✨ 🎉 🌙 ✅ ☕ 🤗 (wala sa diretso), humor
ayon sa tono, walang Tagalog sa English, walang bawal na salita, catchphrase sa
advice/close lang, walang doble (pati sa gold), max 30 variants bawat
section/slot/lang/style.
