package com.llmchat.llm_chat

import android.util.Log

/**
 * JNI Bridge to llama.cpp native library
 */
class LlamaBridge {
    companion object {
        private const val TAG = "LlamaBridge"

        init {
            try {
                System.loadLibrary("llama_bridge")
                Log.i(TAG, "Native library loaded successfully")
            } catch (e: UnsatisfiedLinkError) {
                Log.e(TAG, "Failed to load native library: ${e.message}")
            }
        }
    }

    /**
     * Load a model from the given path
     * @param path Path to the GGUF model file
     * @param contextLength Context length to use
     * @param threads Number of threads (0 for auto)
     * @return true if model loaded successfully
     */
    external fun loadModel(path: String, contextLength: Int, threads: Int): Boolean

    /**
     * Generate text from a prompt
     * @param prompt Input prompt
     * @param maxTokens Maximum tokens to generate
     * @param temperature Sampling temperature
     * @return Generated text
     */
    external fun generate(prompt: String, maxTokens: Int, temperature: Float): String

    /**
     * Stop ongoing generation
     */
    external fun stopGeneration()

    /**
     * Unload the current model and free resources
     */
    external fun freeModel()

    /**
     * Check if a model is currently loaded
     * @return true if model is loaded
     */
    external fun isModelLoaded(): Boolean

    /**
     * Get the current context length
     * @return Context length or 0 if no model loaded
     */
    external fun getContextLength(): Int

    /**
     * Get library version info
     * @return Version string
     */
    external fun getVersion(): String
}
