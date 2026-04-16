import 'package:flutter/services.dart';

class PlatformChannels {
  PlatformChannels._();

  static const MethodChannel llm = MethodChannel('rural_health_ai/llm');
  static const MethodChannel deviceInfo = MethodChannel('rural_health_ai/device_info');
  static const MethodChannel connectivity = MethodChannel('rural_health_ai/connectivity');
}
