/// Application configuration constants
class AppConfig {
  AppConfig._();

  // App Info
  static const String appName = 'Aura AI';
  static const String appVersion = '1.0.0';

  // Storage
  static const String storageBoxName = 'aura_storage';

  // Paywall Configuration
  static const int freeMessageLimit = 2;
  static const int trialDays = 3;
  static const double weeklyPriceUsd = 6.99;

  // AI Configuration
  static const int maxTokensPerRequest = 4096;
  static const double temperatureDefault = 0.7;

  // Voice Configuration
  static const int maxVoiceRecordingSeconds = 120;
  static const String whisperModel = 'whisper-large-v3';

  // Document Configuration
  static const int maxDocumentSizeMb = 10;
  static const List<String> supportedDocumentTypes = [
    'pdf',
    'doc',
    'docx',
    'txt',
    'png',
    'jpg',
    'jpeg',
  ];

  // Regional Settings
  static const Map<String, RegionalConfig> regions = {
    'BR': RegionalConfig(
      countryCode: 'BR',
      languageCode: 'pt',
      currencyCode: 'BRL',
      currencySymbol: 'R\$',
      formalAddress: 'Você',
      weeklyPriceLocal: 34.90,
    ),
    'MX': RegionalConfig(
      countryCode: 'MX',
      languageCode: 'es',
      currencyCode: 'MXN',
      currencySymbol: '\$',
      formalAddress: 'Tú',
      weeklyPriceLocal: 129.00,
    ),
  };
}

class RegionalConfig {
  final String countryCode;
  final String languageCode;
  final String currencyCode;
  final String currencySymbol;
  final String formalAddress;
  final double weeklyPriceLocal;

  const RegionalConfig({
    required this.countryCode,
    required this.languageCode,
    required this.currencyCode,
    required this.currencySymbol,
    required this.formalAddress,
    required this.weeklyPriceLocal,
  });
}
