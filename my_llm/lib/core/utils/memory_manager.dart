import 'dart:io';
import '../../data/datasources/local/app_database.dart';

class MemoryManager {
  /// Reserve memory for app + OS overhead (increased for Android 16)
  static const int _reservedMemoryMB = 600;

  /// Minimum safe context length
  static const int _minContextLength = 512;

  /// Maximum context length we support
  static const int _maxContextLength = 32768;

  /// Estimate max context length based on model size and available RAM
  static int calculateMaxContextLength({
    required int modelSizeBytes,
    required int availableRamMB,
    required ModelQuantization quantization,
  }) {
    final modelSizeMB = modelSizeBytes ~/ (1024 * 1024);
    final availableForContext = availableRamMB - modelSizeMB - _reservedMemoryMB;

    if (availableForContext <= 0) {
      return _minContextLength;
    }

    // Memory per token varies by quantization
    final bytesPerToken = _getBytesPerToken(quantization);

    final maxContext = (availableForContext * 1024 * 1024) ~/ bytesPerToken;
    return maxContext.clamp(_minContextLength, _maxContextLength);
  }

  /// Get bytes per token based on quantization type
  static int _getBytesPerToken(ModelQuantization quantization) {
    return switch (quantization) {
      ModelQuantization.q2_k => 256,
      ModelQuantization.q3_k_m => 384,
      ModelQuantization.q4_0 || ModelQuantization.q4_k_m => 512,
      ModelQuantization.q5_k_m => 640,
      ModelQuantization.q6_k => 768,
      ModelQuantization.q8_0 => 1024,
      ModelQuantization.f16 => 2048,
      ModelQuantization.f32 => 4096,
    };
  }

  /// Get device available RAM (estimate)
  static Future<int> getAvailableRamMB() async {
    if (Platform.isAndroid) {
      // For Android, we'd need to use platform channels to get actual memory
      // For now, return a conservative estimate
      return 4096; // Default fallback for modern Android devices
    } else if (Platform.isIOS) {
      // iOS devices typically have less RAM but better memory management
      return 3072; // Conservative for iOS
    } else if (Platform.isMacOS) {
      // macOS devices typically have more RAM
      return 8192;
    }
    return 2048; // Very conservative fallback
  }

  /// Calculate optimal thread count for inference
  static int getOptimalThreadCount() {
    final cores = Platform.numberOfProcessors;
    // Use half of cores for inference, leave rest for UI
    // Clamp between 2 and 8 threads
    return (cores / 2).clamp(2, 8).toInt();
  }

  /// Check if a model can be loaded with the available memory
  static Future<bool> canLoadModel({
    required int modelSizeBytes,
    required ModelQuantization quantization,
    int requestedContextLength = 2048,
  }) async {
    final availableRam = await getAvailableRamMB();
    final modelSizeMB = modelSizeBytes ~/ (1024 * 1024);

    // Check if model size alone exceeds available memory
    if (modelSizeMB + _reservedMemoryMB >= availableRam) {
      return false;
    }

    // Calculate maximum possible context length
    final maxContext = calculateMaxContextLength(
      modelSizeBytes: modelSizeBytes,
      availableRamMB: availableRam,
      quantization: quantization,
    );

    // Check if we can satisfy the requested context length
    return maxContext >= requestedContextLength.clamp(_minContextLength, _maxContextLength);
  }

  /// Format bytes to human-readable string
  static String formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    } else {
      return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
    }
  }

  /// Get recommended quantization based on available memory
  static ModelQuantization getRecommendedQuantization(int availableRamMB) {
    if (availableRamMB >= 8192) {
      return ModelQuantization.q6_k; // High quality for devices with lots of RAM
    } else if (availableRamMB >= 6144) {
      return ModelQuantization.q5_k_m; // Good quality
    } else if (availableRamMB >= 4096) {
      return ModelQuantization.q4_k_m; // Balanced
    } else if (availableRamMB >= 3072) {
      return ModelQuantization.q4_0; // Lower memory usage
    } else {
      return ModelQuantization.q3_k_m; // Minimum quality for low-memory devices
    }
  }

  /// Get quantization display name
  static String getQuantizationName(ModelQuantization quantization) {
    return switch (quantization) {
      ModelQuantization.q2_k => 'Q2_K (Very Small)',
      ModelQuantization.q3_k_m => 'Q3_K_M (Small)',
      ModelQuantization.q4_0 => 'Q4_0 (Medium)',
      ModelQuantization.q4_k_m => 'Q4_K_M (Balanced)',
      ModelQuantization.q5_k_m => 'Q5_K_M (High Quality)',
      ModelQuantization.q6_k => 'Q6_K (Very High)',
      ModelQuantization.q8_0 => 'Q8_0 (Extreme)',
      ModelQuantization.f16 => 'F16 (Half Precision)',
      ModelQuantization.f32 => 'F32 (Full Precision)',
    };
  }
}
