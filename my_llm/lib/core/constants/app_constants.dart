/// Application-wide constants
class AppConstants {
  // App metadata
  static const String appName = 'LLM Chat';
  static const String appVersion = '1.0.0';

  // Model defaults
  static const int defaultContextLength = 2048;
  static const int defaultMaxTokens = 512;
  static const double defaultTemperature = 0.7;
  static const double defaultTopP = 0.9;
  static const int defaultTopK = 40;

  // Inference settings
  static const int minContextLength = 512;
  static const int maxContextLength = 32768;
  static const int minTokens = 1;
  static const int maxTokens = 4096;
  static const double minTemperature = 0.0;
  static const double maxTemperature = 2.0;

  // UI settings
  static const int chatMessagePageSize = 50;
  static const Duration messageAnimationDuration = Duration(milliseconds: 300);
  static const Duration streamingDelay = Duration(milliseconds: 50);

  // Database
  static const String databaseName = 'llm_chat.sqlite';
  static const int databaseVersion = 1;

  // File paths
  static const String modelsDirectory = 'models';
  static const String downloadsDirectory = 'downloads';

  // Network
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(minutes: 30);
  static const int maxRetries = 3;
}
