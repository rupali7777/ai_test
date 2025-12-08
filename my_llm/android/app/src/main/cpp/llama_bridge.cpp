#include <jni.h>
#include <android/log.h>
#include <string>
#include <thread>
#include <atomic>
#include <memory>

// When llama.cpp is integrated, uncomment:
// #include "llama.h"

#define LOG_TAG "LlamaBridge"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, LOG_TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, LOG_TAG, __VA_ARGS__)
#define LOGW(...) __android_log_print(ANDROID_LOG_WARN, LOG_TAG, __VA_ARGS__)

// Global state (will be replaced with proper llama.cpp context)
static std::atomic<bool> g_model_loaded{false};
static std::atomic<bool> g_stop_generation{false};
static std::atomic<int> g_context_length{0};

extern "C" {

/**
 * Load a model from the given path
 * @param model_path Path to the GGUF model file
 * @param n_ctx Context length
 * @param n_threads Number of threads to use
 * @return true if model loaded successfully
 */
JNIEXPORT jboolean JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_loadModel(
    JNIEnv* env,
    jobject thiz,
    jstring model_path,
    jint n_ctx,
    jint n_threads) {

    const char* path = env->GetStringUTFChars(model_path, nullptr);
    LOGI("Loading model from: %s", path);
    LOGI("Context length: %d, Threads: %d", n_ctx, n_threads);

    // TODO: Integrate llama.cpp model loading
    // For now, simulate successful load
    /*
    llama_model_params model_params = llama_model_default_params();
    model_params.n_gpu_layers = 0; // CPU only for mobile

    llama_model* model = llama_model_load_from_file(path, model_params);
    if (!model) {
        LOGE("Failed to load model");
        env->ReleaseStringUTFChars(model_path, path);
        return JNI_FALSE;
    }

    llama_context_params ctx_params = llama_context_default_params();
    ctx_params.n_ctx = n_ctx;
    ctx_params.n_threads = n_threads > 0 ? n_threads : std::thread::hardware_concurrency() / 2;
    ctx_params.n_batch = 512;

    llama_context* ctx = llama_init_from_model(model, ctx_params);
    if (!ctx) {
        LOGE("Failed to create context");
        llama_model_free(model);
        return JNI_FALSE;
    }
    */

    env->ReleaseStringUTFChars(model_path, path);

    g_model_loaded.store(true);
    g_context_length.store(n_ctx);

    LOGI("Model loaded successfully (stub)");
    return JNI_TRUE;
}

/**
 * Generate text from a prompt
 * @param prompt The input prompt
 * @param max_tokens Maximum tokens to generate
 * @param temperature Sampling temperature
 * @return Generated text
 */
JNIEXPORT jstring JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_generate(
    JNIEnv* env,
    jobject thiz,
    jstring prompt,
    jint max_tokens,
    jfloat temperature) {

    if (!g_model_loaded.load()) {
        LOGE("Model not loaded");
        return env->NewStringUTF("");
    }

    const char* prompt_str = env->GetStringUTFChars(prompt, nullptr);
    LOGI("Generating with prompt: %s", prompt_str);
    LOGI("Max tokens: %d, Temperature: %.2f", max_tokens, temperature);

    // TODO: Integrate llama.cpp inference
    // For now, return a stub response
    std::string response = "[Stub] This is a test response. llama.cpp integration pending.";

    env->ReleaseStringUTFChars(prompt, prompt_str);
    return env->NewStringUTF(response.c_str());
}

/**
 * Stop ongoing generation
 */
JNIEXPORT void JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_stopGeneration(
    JNIEnv* env,
    jobject thiz) {

    LOGI("Stopping generation");
    g_stop_generation.store(true);
}

/**
 * Unload the current model and free resources
 */
JNIEXPORT void JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_freeModel(
    JNIEnv* env,
    jobject thiz) {

    LOGI("Freeing model");

    // TODO: Free llama.cpp resources
    /*
    if (g_ctx) {
        llama_free(g_ctx);
        g_ctx = nullptr;
    }
    if (g_model) {
        llama_model_free(g_model);
        g_model = nullptr;
    }
    */

    g_model_loaded.store(false);
    g_context_length.store(0);

    LOGI("Model freed");
}

/**
 * Check if a model is currently loaded
 * @return true if model is loaded
 */
JNIEXPORT jboolean JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_isModelLoaded(
    JNIEnv* env,
    jobject thiz) {

    return g_model_loaded.load() ? JNI_TRUE : JNI_FALSE;
}

/**
 * Get the current context length
 * @return Context length or 0 if no model loaded
 */
JNIEXPORT jint JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_getContextLength(
    JNIEnv* env,
    jobject thiz) {

    return g_context_length.load();
}

/**
 * Get library version info
 * @return Version string
 */
JNIEXPORT jstring JNICALL
Java_com_llmchat_llm_1chat_LlamaBridge_getVersion(
    JNIEnv* env,
    jobject thiz) {

    // TODO: Return actual llama.cpp version
    return env->NewStringUTF("llama.cpp bridge v1.0.0 (stub)");
}

} // extern "C"
