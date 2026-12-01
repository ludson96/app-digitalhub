import 'dart:io';
import 'package:flutter/foundation.dart';

class AppConfig {
  AppConfig._();

  // Emuladores Android usam 10.0.2.2 para acessar o localhost da máquina host
  // Dispositivos físicos ou Web/Desktop usam localhost ou IP da rede local
  static String get apiBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:3333/api';
    }
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3333/api';
    }
    return 'http://localhost:3333/api';
  }

  static const String appName = 'DigitalHub';
  static const int connectTimeoutSeconds = 15;
  static const int receiveTimeoutSeconds = 15;
}
