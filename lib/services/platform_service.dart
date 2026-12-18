import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Android's `mizan/platform` channel (MainActivity): the phone's maker and
/// its battery settings. Neither needs a permission.
class PlatformService {
  const PlatformService();

  static const _channel = MethodChannel('mizan/platform');

  /// `Build.MANUFACTURER`, lower-cased; '' where there is no channel.
  Future<String> manufacturer() async {
    try {
      return await _channel.invokeMethod<String>('manufacturer') ?? '';
    } on Exception catch (e) {
      debugPrint('Mizan: reading the manufacturer failed: $e');
      return '';
    }
  }

  /// The system's battery optimisation list, else Mizan's app info; false
  /// when neither opened.
  Future<bool> openBatterySettings() async {
    try {
      return await _channel.invokeMethod<bool>('openBatterySettings') ?? false;
    } on Exception catch (e) {
      debugPrint('Mizan: opening battery settings failed: $e');
      return false;
    }
  }
}

final platformServiceProvider = Provider((ref) => const PlatformService());
