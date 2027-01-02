import 'dart:io';
import 'dart:math';

import 'package:llamadart/llamadart.dart';

/// Settings ng Zoe's Brain (Qwen sa phone).
/// Isang config para sa lahat ng phones — kapag binago dito, pareho sa lahat.
class InferenceConfig {
  InferenceConfig._();

  /// Ilang tokens ang kayang "tandaan" ni Qwen sa isang usapan.
  /// 2048 = sapat para sa system prompt + ilang turns, mababa ang RAM.
  static const contextSize = 2048;

  /// Default na haba ng sagot (tokens). Maikli lang para mabilis.
  static const defaultMaxTokens = 256;

  // ───────────── Z2: si Zoe na nagsasalita (ZoeSpeaker, Plus 2B lang) ─────────────

  /// Haba ng sariling sagot ni Zoe (tokens). Dec 5: 64 → 40 — isang maikling
  /// pangungusap (≈ 15 salita); mas maikli = mas mabilis (≈ 5 tok/s sa CPU).
  /// Ang Sandbox (ReplyChecker.maxChars = 280 letra) ang huling bantay.
  static const speakMaxTokens = 40;

  /// Gaano katagal hihintayin si Qwen ("typing…") bago script line.
  /// Kasama ang paghihintay sa load at sa naunang generation.
  /// Jan 2, 2027 (AC): 8 → 30 s para sa damdamin. Mga 11 s ang buong sagot sa
  /// phone niya, kaya hindi umaabot sa 8 s. Pinakamahaba lang ito: lalabas
  /// agad ang sagot kapag tapos na si Qwen.
  static const speakTimeout = Duration(seconds: 30);

  /// Polish 2 (Dec 28): ISANG sagot lang ang lumalabas sa chat — hindi na
  /// pinapalitan ang bubble (inalis ang "script muna, palitan pagkatapos" ng
  /// Dec 5). Hinihintay si Qwen hanggang [speakTimeout]; kapag 2 beses na
  /// magkasunod siyang hindi umabot, script line agad (SpeakGate).
  ///
  /// chat-2: ORDINARYONG USAPAN ("I just got home", "what do you mean"). Mga
  /// 6 s ang sagot sa phone ni AC. (Dati: 20 s, pagkatapos pa ng hula.)
  static const talkTimeout = Duration(seconds: 15);

  /// chat-2: kapag nagsusulat na si Qwen pagdating ng limit, bigyan pa ng
  /// ganito katagal para matapos ang pangungusap.
  static const speakGrace = Duration(seconds: 4);

  /// chat-2: pinakamatagal na paghihintay sa hula ng intent sa chat. (Ang 40 s
  /// ng IntentClassifier ay para sa Developer.)
  static const labelTimeout = Duration(seconds: 15);

  /// chat-2: ganito na katagal ang hula → hindi na magpapasagot pa kay Qwen
  /// (isang mahabang hintay lang bawat mensahe).
  static const labelBudget = Duration(seconds: 6);

  /// Developer › 20 lang (pang-sukat); hindi na ginagamit sa chat.
  static const speakBackgroundTimeout = Duration(seconds: 120);

  // ───────────── Polish 2: paliwanag ng Zoe Knowledge (Plus) ─────────────

  /// Ipapaliwanag ba ni Qwen + boses ni Zoe (LoRA) ang sagot ng Knowledge?
  /// OFF muna: ang LoRA v1 ay hindi sinanay magpaliwanag ng facts at mabagal pa
  /// (Dec 5: ~5 tok/s). I-ON kapag pasado na ang LoRA v2 sa phone.
  /// OFF → ang buod na gawa ng code (KnowledgeAnswerer.compose) ang sagot.
  static const knowledgeQwen = false;
  static const knowledgeMaxTokens = 140;
  static const knowledgeTimeout = Duration(seconds: 120);

  /// Pinakamahabang mensahe ng user na ibibigay kay Qwen (letra).
  static const speakMaxInput = 300;

  // ───────────── Z4c-fix: pagtigil ni Qwen ─────────────

  /// Ilang token ng prompt ang binabasa ni llama.cpp sa isang tawag (n_ubatch).
  /// Ang Stop ay tinitingnan lang BAGO ang bawat tawag — sa default na 512,
  /// ang buong prompt (≈ 400–600 tokens) ay isang tawag, kaya hindi mapigil si
  /// Qwen hangga't hindi niya natatapos basahin (ito ang "ZOE is Generating"
  /// sa Developer › 14 pagkatapos ng timeout). 128 → humihinto sa loob ng
  /// ~1 s; halos pareho ang bilis sa CPU.
  static const promptChunk = 128;

  // ───────────── chat-0: naaalalang simula ng prompt ─────────────

  /// ON = hindi na binabasa ulit ang system prompt bawat mensahe
  /// (`QwenEngine.generate(stable:)`). Developer › 14 lang ang nagpapatay nito
  /// (sa RAM), para maikumpara ang bilis.
  static bool promptCache = true;

  /// Mas maikli rito (token) → hindi sulit i-save.
  static const promptCacheMin = 24;

  /// Gaano katagal hihintayin na tumigil si Qwen pagkatapos ng Stop.
  static const stopWait = Duration(seconds: 3);

  /// CPU threads: max 4 para hindi gamitin ang lahat ng cores
  /// (mas umiinit at mas mabagal kapag pati maliliit na cores).
  static int get threads => max(2, min(4, Platform.numberOfProcessors));

  // ───────────── Dec 5: pang-sukat sa Developer › 14 (sa RAM lang) ─────────────

  /// Pinili sa Developer › 14 (null = default). Hindi sine-save — bumabalik sa
  /// default pagsara ng app. Si Qwen lang (hindi ang e5).
  static int? threadsOverride;
  static int? chunkOverride;

  /// Threads / chunk na talagang gamit ni Qwen.
  static int get qwenThreads => threadsOverride ?? threads;
  static int get qwenChunk => chunkOverride ?? promptChunk;

  /// CPU lang muna — experimental pa ang GPU (Vulkan) sa Android
  /// at iba-iba bawat phone. Same model + same settings sa lahat.
  static ModelParams get modelParams => ModelParams(
        contextSize: contextSize,
        device: ComputeDevice.cpu,
        gpuLayers: 0,
        numberOfThreads: qwenThreads,
        numberOfThreadsBatch: qwenThreads,
        microBatchSize: qwenChunk, // Z4c-fix: mapipigil habang binabasa ang prompt
      );

  /// Sampling para sa normal na chat (Qwen non-thinking recommended).
  static GenerationParams chat({int? maxTokens}) => GenerationParams(
        maxTokens: maxTokens ?? defaultMaxTokens,
        temp: 0.7,
        topP: 0.8,
        topK: 20,
        penalty: 1.0,
      );

  /// Para sa JSON (intent extraction) — mas "sigurado", hindi creative.
  static GenerationParams json({int? maxTokens}) => GenerationParams(
        maxTokens: maxTokens ?? defaultMaxTokens,
        temp: 0.1,
        topP: 0.9,
        topK: 20,
        penalty: 1.0,
      );
}