import 'dart:ffi' show Abi;
import 'dart:io' show ProcessInfo;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Impormasyon ng phone para sa Zoe's Brain (channel: zoe/device).
/// Ginagamit para malaman kung kaya ng phone ang Zoe Plus at (Z1) ang
/// embedding model.
/// null = hindi nalaman (hal. hindi Android) → hindi natin iba-block.
class DeviceMemory {
  DeviceMemory._();

  static const _channel = MethodChannel('zoe/device');

  static int? _totalRamMb;

  /// Kabuuang RAM ng phone sa MB. Hindi nagbabago, kaya isang beses lang kinukuha.
  /// Ang phone na "6 GB" ay mga 5400–5800 MB dito.
  static Future<int?> totalRamMb() async {
    final cached = _totalRamMb;
    if (cached != null) return cached;
    final value = await _read('totalRamMb');
    if (value != null) _totalRamMb = value;
    return value;
  }

  /// Free space sa app storage sa MB (nagbabago, kaya laging bagong basa).
  static Future<int?> freeStorageMb() => _read('freeStorageMb');

  /// Z1: libreng RAM ng buong phone NGAYON (MB) — ActivityManager.availMem.
  /// Laging bagong basa (nagbabago bawat segundo).
  static Future<int?> availRamMb() => _read('availRamMb');

  /// Z1: true = sinasabi ng Android na kulang na ang RAM (lowMemory) →
  /// huwag mag-load ng model. null = hindi nalaman.
  static Future<bool?> lowMemory() async {
    try {
      return await _channel.invokeMethod<bool>('lowMemory');
    } catch (e) {
      debugPrint('[Device] lowMemory failed: $e');
      return null;
    }
  }

  /// Z1: 64-bit ang app ngayon (arm64 / x64). Ang 32-bit ay keyword lang.
  static bool get is64Bit {
    final abi = Abi.current();
    return abi == Abi.androidArm64 ||
        abi == Abi.androidX64 ||
        abi == Abi.linuxX64 ||
        abi == Abi.linuxArm64 ||
        abi == Abi.macosArm64 ||
        abi == Abi.macosX64 ||
        abi == Abi.windowsX64 ||
        abi == Abi.windowsArm64 ||
        abi == Abi.iosArm64;
  }

  /// Z1: gaano kalaki ang ginagamit ng Zoe app mismo sa RAM ngayon (MB,
  /// RSS — kasama ang bahagi ng model na nabasa na). Para sa spike.
  static int get appRssMb {
    try {
      return ProcessInfo.currentRss ~/ (1024 * 1024);
    } catch (_) {
      return 0;
    }
  }

  static Future<int?> _read(String method) async {
    try {
      final value = await _channel.invokeMethod<int>(method);
      return (value == null || value <= 0) ? null : value;
    } catch (e) {
      debugPrint('[Device] $method failed: $e');
      return null;
    }
  }
}