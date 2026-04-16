import 'dart:io';

import '../platform/platform_channels.dart';

class DeviceCapability {
  const DeviceCapability({
    required this.totalRamMb,
    required this.availableRamMb,
    required this.freeStorageMb,
    required this.cpuCores,
    required this.deviceId,
  });

  final int totalRamMb;
  final int availableRamMb;
  final int freeStorageMb;
  final int cpuCores;
  final String deviceId;

  bool get hasEnoughRAMForLLM => totalRamMb >= 2048;
  bool get hasEnoughStorage => freeStorageMb >= 2048;
  bool get fullMode => hasEnoughRAMForLLM && hasEnoughStorage;

  static Future<DeviceCapability> assess() async {
    try {
      final result = await PlatformChannels.deviceInfo.invokeMapMethod<String, dynamic>('getDeviceInfo');
      final map = Map<String, dynamic>.from(result ?? const {});
      return DeviceCapability(
        totalRamMb: (map['totalRAM'] as num?)?.toInt() ?? 0,
        availableRamMb: (map['availableRAM'] as num?)?.toInt() ?? 0,
        freeStorageMb: (map['freeStorageMB'] as num?)?.toInt() ?? 0,
        cpuCores: (map['cpuCores'] as num?)?.toInt() ?? Platform.numberOfProcessors,
        deviceId: map['deviceId']?.toString() ?? 'unknown-device',
      );
    } catch (_) {
      return DeviceCapability(
        totalRamMb: 0,
        availableRamMb: 0,
        freeStorageMb: 0,
        cpuCores: Platform.numberOfProcessors,
        deviceId: 'unknown-device',
      );
    }
  }
}
