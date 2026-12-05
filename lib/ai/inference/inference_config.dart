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
  /// Aayusin ayon sa sukat sa phone (Developer › 14).
  static const speakTimeout = Duration(seconds: 8);

  /// Dec 5 (script muna): sa chat, lumalabas agad ang script line ni Zoe at
  /// pinapalitan ng sagot ni Qwen kapag dumating at pumasa sa Sandbox.
  /// Ito ang hintay sa background (walang "typing…" na nakikita ang user).
  /// Dec 5 (AC): hayaan si Qwen — 30 s → 120 s. Safety net lang ito kung
  /// ma-stuck; sa normal, kusang natatapos si Qwen (≤ 40 token) at hinihinto
  /// kapag nag-send ulit ang user o isinara ang chat.
  static const speakBackgroundTimeout = Duration(seconds: 120);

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