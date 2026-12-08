# training/ — Boses ni Zoe (LoRA)

Dito ginagawa ang **`zoe-voice-vX.gguf`**: maliit na LoRA adapter (F16, ~21 MB) para sa
**Zoe Plus** (Qwen3.5-2B Q4_K_M ni Unsloth). **Hindi kasama sa APK** ang folder na ito.
Dina-download ng app ang adapter mula sa Hugging Face, kasabay ng Zoe Plus (Z5d-2).

```
tool/lora/build_dataset.py     gumagawa ng training data (sariling scripts ni Zoe lang)
training/zoe_lora_colab.ipynb  training sa Google Colab (Step 0–9)
training/data/                 train.jsonl + eval.jsonl  ← gitignored, hindi ipinu-push
```

**Patakaran (Play Store):** sariling linya lang ni Zoe at pekeng Context Pack ang laman ng data.
Walang data ng user, walang 👍 examples mula sa phone, walang crisis / hotline / health / pera / legal na linya.

---

## A. Ihanda sa PC

```
python tool/lora/build_dataset.py
python tool/lora/build_dataset.py --samples 10   # silipin ang 10 random na halimbawa
```

Gagawa ito ng `training/data/train.jsonl` at `eval.jsonl` (90/10). Silipin muna ang `--samples`
bago mag-train.

## B. Ihanda ang Colab

1. Buksan ang `training/zoe_lora_colab.ipynb` sa Google Colab.
2. **Runtime › Change runtime type › T4 GPU** › Save.
3. **Secrets** (🔑 sa kaliwa) › `HF_TOKEN` = Hugging Face token na may **Write** › i-ON ang "Notebook access".
4. Isang Colab tab lang ang bukas.

## C. Patakbuhin (isa-isa, mula itaas)

| Step | Ano | Tagal |
|---|---|---|
| 0 | Settings (`HF_REPO`) | — |
| 1 | Install (Unsloth, transformers v5, torchvision fix) | ~3–5 min |
| 2 | GPU + Google Drive | ~1 min |
| 3 | Data (mula Drive `zoe-lora/data/` o upload) | ~1 min |
| 4 | Load Qwen3.5-2B + LoRA (16-bit, r 16) | ~2–4 min |
| 5 | Format (prompt = pareho sa app, `enable_thinking=False`) | ~1 min |
| 6 | **Train (2 epoch)** — checkpoint sa Drive bawat 500 step | **~3 oras** sa T4 |
| 7 | Quick test: base vs LoRA | ~2 min |
| 8 | Export → `.gguf` + suri laban sa base ng app | ~5 min |
| 9 | Upload sa Hugging Face (public) | ~1 min |

**Na-disconnect?** Patakbuhin ulit ang Step 0 → 6. Itutuloy mula sa huling checkpoint sa Drive.

**Bagong data?** Burahin muna ang luma sa Drive `zoe-lora/data/` at `zoe-lora/checkpoints/`.

### Resulta ng v1 (Dec 6, 2026)

| | |
|---|---|
| Data | 17,168 train / 1,592 eval |
| Setting | r 16, alpha 16, 2 epoch, batch 8, lr 2e-4 cosine, seed 3407 |
| Eval loss | 0.833 → **0.302** (step 4000, pinili) — patag na mula step 3000 |
| File | `zoe-voice-v1.gguf` · 21,836,800 bytes |
| SHA-256 | `55a8307dc53aa72ca91a8c6798b7ec7cda1536e1a56940ddc077f8abb5864eee` |
| Link | `https://huggingface.co/pAULP02/zoe_voice/resolve/main/zoe-voice-v1.gguf` |
| Scale sa app | **0.5** (pinili sa phone test, Z5c-3) |

## D. Ilagay sa app

1. Kunin ang **eksaktong laki** (bytes) at **SHA-256** ng `.gguf`:
   ```
   (Get-Item "$HOME\Downloads\zoe-voice-v1.gguf").Length
   Get-FileHash "$HOME\Downloads\zoe-voice-v1.gguf" -Algorithm SHA256
   ```
2. Tingnan sa Incognito kung **Public** ang Hugging Face repo.
3. Palitan ang `LoraModels` sa `lib/ai/lora/lora_models.dart` (URL + SHA-256 + bytes) at
   `ZoeVoice.spec` sa `lib/ai/lora/zoe_voice.dart` kung bagong bersyon.
4. Phone test: **Developer › 18 › Patakbuhin A/B** (maikling prompt + "Totoong Zoe prompt") → Kopyahin → ipadala kay Claude.

---

## Troubleshooting

| Problema | Ayos |
|---|---|
| Error sa torchvision / `torchvision::nms` | Step 1 ang nag-aayos (`torchvision==0.23.0`). **Restart session** pagkatapos ng pip na nagpalit sa torch. Huwag patakbuhin ulit ang Step 1 kapag naka-load na ang torch. |
| "Kailangan ang transformers v5" | Patakbuhin ulit ang Step 1, Restart session, tapos Step 0 → 2. |
| Mabagal ang unang Step 4 | Normal: kino-compile ang Mamba Triton kernels. |
| Na-disconnect sa Step 6 | Step 0 → 6 ulit. Auto-resume mula sa checkpoint sa Drive. |
| Step 8: "hindi tugma" | Huwag gamitin ang file. Mali ang base o may natirang vision key. Tingnan ang log. |
| **Step 9 nag-hang** (nangyari sa v1) | I-download ang `.gguf` mula sa Drive `zoe-lora/out/`, tapos i-upload nang mano-mano sa huggingface.co (Files › Add file › Upload). |
| Nag-crash ang app sa LoRA | Hindi dapat: base ang gamit kapag pumalya (`ZoeVoice.markBroken`, 30 min). Tingnan ang error sa Developer › 18. |

## Para sa v1.1 (mula sa phone test)

- Dagdagan ng masasayang mensahe para hindi "ang bigat…" ang sagot sa "ang saya ko today".
- Dagdagan ng tanong na dapat sagutin nang diretso (hal. "kinakabahan ako bukas" → banggitin ang bukas / kaba), hindi puro "I'm listening".
- Sundin ang wika ng user (Tagalog → Tagalog / Taglish).
- Sapat na ang 2 epoch.
