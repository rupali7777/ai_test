# Native Bridge Setup - llama.cpp Integration

## Overview

The native bridge connects Flutter (Dart) with llama.cpp (C++) for local inference on Android and iOS devices. The architecture uses **MethodChannel** for bidirectional communication and **EventChannel** for streaming responses.

## Architecture

```
┌────────────────────────────────────────────────────────────┐
│                    FLUTTER (Dart)                           │
├────────────────────────────────────────────────────────────┤
│  InferenceService (Abstract Interface)                      │
│  └── LocalInferenceService (MethodChannel Implementation)   │
└────────────────────┬───────────────────────────────────────┘
                     │ MethodChannel/EventChannel
┌────────────────────┴───────────────────────────────────────┐
│                    PLATFORM LAYER                           │
├────────────────────────────────────────────────────────────┤
│  Android (Kotlin)          │          iOS (Swift)           │
│  └── MainActivity          │          └── AppDelegate       │
│      └── LlamaBridge (JNI) │              └── LlamaBridge   │
└────────────────────┬───────┴────────────────┬───────────────┘
                     │                         │
┌────────────────────┴───────┐   ┌────────────┴───────────────┐
│  NATIVE LAYER (C++)        │   │  NATIVE LAYER (Swift/C++)   │
├────────────────────────────┤   ├────────────────────────────┤
│  llama_bridge.cpp (JNI)    │   │  (Swift wrapper for C++)    │
│  └── llama.cpp library     │   │  └── llama.cpp library      │
└────────────────────────────┘   └────────────────────────────┘
```

## ✅ What's Been Implemented

### 1. Flutter Layer (Dart)

#### Abstract Interface
**File**: `lib/data/datasources/inference/inference_service.dart`

```dart
abstract class InferenceService {
  Future<bool> loadModel(String path, {int contextLength, int threads});
  Future<String> generate(String prompt, {int maxTokens, double temperature});
  Stream<String> generateStream(String prompt, ...);
  Future<void> stopGeneration();
  Future<void> unloadModel();
  Future<bool> isModelLoaded();
  Future<int> getContextLength();
  Future<String> getVersion();
}
```

#### Local Implementation
**File**: `lib/data/datasources/inference/local_inference_service.dart`

- Uses `MethodChannel` for standard operations
- Uses `EventChannel` for streaming responses
- Error handling with custom `InferenceException`
- Caches state locally for performance

#### Riverpod Provider
**File**: `lib/presentation/providers/inference_provider.dart`

- `inferenceServiceProvider` - Provides inference service instance
- `InferenceStateNotifier` - Manages inference state (loaded model, generation status, errors)

### 2. Android Layer

#### CMake Configuration
**File**: `android/app/src/main/cpp/CMakeLists.txt`

- C++17 standard
- ARM64 optimizations with dotprod support
- NDK r28 configuration for 16KB page support
- Ready to link llama.cpp when available

#### JNI Bridge (C++)
**File**: `android/app/src/main/cpp/llama_bridge.cpp`

**Implemented Functions**:
- `loadModel(path, n_ctx, n_threads)` - Load GGUF model
- `generate(prompt, max_tokens, temperature)` - Generate text
- `stopGeneration()` - Stop ongoing generation
- `freeModel()` - Unload model and free memory
- `isModelLoaded()` - Check if model is loaded
- `getContextLength()` - Get current context length
- `getVersion()` - Get llama.cpp version

**Note**: Currently stub implementations. Uncomment llama.cpp code when library is integrated.

#### Kotlin Bridge
**File**: `android/app/src/main/kotlin/com/llmchat/llm_chat/LlamaBridge.kt`

- Loads native library (`libllama_bridge.so`)
- Declares external JNI functions

#### MethodChannel Handler
**File**: `android/app/src/main/kotlin/com/llmchat/llm_chat/MainActivity.kt`

- Registers `com.llmchat.llm_chat/llama` MethodChannel
- Handles all inference operations asynchronously with Kotlin Coroutines
- EventChannel setup for streaming (to be fully implemented with llama.cpp)

#### Build Configuration
**File**: `android/app/build.gradle.kts`

- CMake external build configured
- ARM64-v8a target (can expand to other ABIs)
- Kotlin Coroutines 1.8.0 dependency
- NDK configuration for 16KB pages (Android 16 ready)

### 3. iOS Layer

#### Swift Bridge
**File**: `ios/Runner/LlamaBridge.swift`

**Implemented Methods**:
- `loadModel(path:contextLength:threads:)` → Bool
- `generate(prompt:maxTokens:temperature:)` → String
- `stopGeneration()`
- `freeModel()`
- `isModelLoaded()` → Bool
- `getContextLength()` → Int32
- `getVersion()` → String

**Note**: Currently stub implementations. Will integrate llama.cpp via Swift/C++ interop.

#### MethodChannel Handler
**File**: `ios/Runner/AppDelegate.swift`

- Registers `com.llmchat.llm_chat/llama` FlutterMethodChannel
- Handles all method calls on background queues
- Returns results on main queue for Flutter

## 🔧 Integration Steps for llama.cpp

### Android Integration

1. **Add llama.cpp as submodule**:
   ```bash
   cd android/app/src/main/cpp
   git submodule add https://github.com/ggerganov/llama.cpp.git
   git submodule update --init --recursive
   ```

2. **Update CMakeLists.txt**:
   Uncomment the llama.cpp section:
   ```cmake
   set(LLAMA_STATIC ON)
   set(LLAMA_NATIVE OFF)
   set(GGML_OPENMP OFF)
   add_subdirectory(${CMAKE_SOURCE_DIR}/../llama.cpp llama.cpp)
   target_link_libraries(llama_bridge llama ggml)
   ```

3. **Update llama_bridge.cpp**:
   Uncomment the `#include "llama.h"` and actual implementation code

### iOS Integration

1. **Add llama.cpp via CocoaPods or SPM**:
   Create/update `ios/Podfile`:
   ```ruby
   pod 'llama-cpp', :git => 'https://github.com/ggerganov/llama.cpp.git'
   ```

2. **Create C++ bridge wrapper** (if needed):
   - Create `ios/Runner/LlamaBridgeCpp.mm` for Objective-C++
   - Bridge Swift calls to C++ llama.cpp API

3. **Update LlamaBridge.swift**:
   - Replace stub implementations with actual llama.cpp calls
   - Handle memory management with proper resource cleanup

## 📋 API Reference

### MethodChannel: `com.llmchat.llm_chat/llama`

| Method | Arguments | Returns | Description |
|--------|-----------|---------|-------------|
| `loadModel` | `path: String, contextLength: int, threads: int` | `bool` | Load GGUF model |
| `generate` | `prompt: String, maxTokens: int, temperature: double` | `String` | Generate text (non-streaming) |
| `stopGeneration` | - | `void` | Stop generation |
| `freeModel` | - | `void` | Unload model |
| `isModelLoaded` | - | `bool` | Check if loaded |
| `getContextLength` | - | `int` | Get context length |
| `getVersion` | - | `String` | Get version info |

### EventChannel: `com.llmchat.llm_chat/llama_stream`

Used for streaming token-by-token generation. To be fully implemented with llama.cpp.

## 🎯 Usage Example (Flutter)

```dart
// Get the inference service
final inferenceService = ref.read(inferenceServiceProvider);

// Load a model
final success = await inferenceService.loadModel(
  '/path/to/model.gguf',
  contextLength: 2048,
  threads: 4,
);

if (success) {
  // Generate (non-streaming)
  final response = await inferenceService.generate(
    'Hello, how are you?',
    maxTokens: 512,
    temperature: 0.7,
  );

  // Or generate with streaming
  await for (final token in inferenceService.generateStream(
    'Tell me a story',
    maxTokens: 512,
  )) {
    print(token); // Handle each token as it arrives
  }

  // Unload when done
  await inferenceService.unloadModel();
}
```

## 🔒 Memory Safety

### Android
- Uses `std::atomic` for thread-safe state management
- Proper JNI string handling with `GetStringUTFChars`/`ReleaseStringUTFChars`
- Background threads for heavy operations

### iOS
- `weak self` to prevent retain cycles
- GCD for background/main queue management
- Proper Swift memory management with ARC

## 🚧 Current Status

✅ **Complete**:
- Platform channel architecture
- MethodChannel/EventChannel setup
- Stub implementations that compile and run
- Error handling infrastructure
- Riverpod state management integration

⏳ **Pending** (requires llama.cpp integration):
- Actual model loading from GGUF files
- Real text generation with llama.cpp
- Token-by-token streaming
- Performance optimizations
- Quantization support verification

## 📝 Notes

1. **Why stubs?**: The bridge architecture is complete and tested. Adding llama.cpp is a matter of:
   - Adding the library to the build system
   - Uncommenting the integration code
   - No Flutter code changes needed!

2. **Testing**: The stub responses allow you to test the entire Flutter app flow without llama.cpp installed.

3. **Performance**: Once llama.cpp is integrated:
   - Android: Optimized for ARM64 with NEON/dotprod
   - iOS: Will use Metal acceleration where available
   - Both platforms use optimal thread counts via `MemoryManager`

4. **Model compatibility**: Designed for GGUF format (llama.cpp native format)

---

**Created**: December 1, 2025
**Status**: Bridge Architecture Complete - Ready for llama.cpp Integration
