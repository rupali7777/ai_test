package com.llmchat.llm_chat

import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.*

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.llmchat.llm_chat/llama"
    private val EVENT_CHANNEL = "com.llmchat.llm_chat/llama_stream"

    private lateinit var bridge: LlamaBridge
    private val mainHandler = Handler(Looper.getMainLooper())
    private val scope = CoroutineScope(Dispatchers.Default + SupervisorJob())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        bridge = LlamaBridge()

        // Method channel for standard calls
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "loadModel" -> {
                    val path = call.argument<String>("path") ?: ""
                    val contextLength = call.argument<Int>("contextLength") ?: 2048
                    val threads = call.argument<Int>("threads") ?: 0

                    scope.launch {
                        try {
                            val success = bridge.loadModel(path, contextLength, threads)
                            mainHandler.post {
                                result.success(success)
                            }
                        } catch (e: Exception) {
                            mainHandler.post {
                                result.error("LOAD_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "generate" -> {
                    val prompt = call.argument<String>("prompt") ?: ""
                    val maxTokens = call.argument<Int>("maxTokens") ?: 512
                    val temperature = call.argument<Double>("temperature")?.toFloat() ?: 0.7f

                    scope.launch {
                        try {
                            val response = bridge.generate(prompt, maxTokens, temperature)
                            mainHandler.post {
                                result.success(response)
                            }
                        } catch (e: Exception) {
                            mainHandler.post {
                                result.error("GENERATE_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "stopGeneration" -> {
                    try {
                        bridge.stopGeneration()
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("STOP_ERROR", e.message, null)
                    }
                }

                "freeModel" -> {
                    scope.launch {
                        try {
                            bridge.freeModel()
                            mainHandler.post {
                                result.success(null)
                            }
                        } catch (e: Exception) {
                            mainHandler.post {
                                result.error("FREE_ERROR", e.message, null)
                            }
                        }
                    }
                }

                "isModelLoaded" -> {
                    try {
                        val loaded = bridge.isModelLoaded()
                        result.success(loaded)
                    } catch (e: Exception) {
                        result.error("CHECK_ERROR", e.message, null)
                    }
                }

                "getContextLength" -> {
                    try {
                        val length = bridge.getContextLength()
                        result.success(length)
                    } catch (e: Exception) {
                        result.error("GET_LENGTH_ERROR", e.message, null)
                    }
                }

                "getVersion" -> {
                    try {
                        val version = bridge.getVersion()
                        result.success(version)
                    } catch (e: Exception) {
                        result.error("GET_VERSION_ERROR", e.message, null)
                    }
                }

                else -> {
                    result.notImplemented()
                }
            }
        }

        // Event channel for streaming (will be implemented when llama.cpp is integrated)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    // TODO: Implement streaming when llama.cpp is integrated
                }

                override fun onCancel(arguments: Any?) {
                    // Stop streaming
                    bridge.stopGeneration()
                }
            }
        )
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
