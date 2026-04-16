package com.ruralhealth.ai

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.withContext

class LlmEngine {
    private var nativeHandle: Long = 0L
    private val _isReady = MutableStateFlow(false)
    private val _isGenerating = MutableStateFlow(false)

    val isReady: StateFlow<Boolean> = _isReady
    val isGenerating: StateFlow<Boolean> = _isGenerating

    suspend fun init(modelPath: String) {
        nativeHandle = withContext(Dispatchers.IO) {
            val threads = minOf(4, Runtime.getRuntime().availableProcessors().coerceAtLeast(1))
            nativeInit(modelPath, 512, threads)
        }
        _isReady.value = nativeHandle != 0L && nativeIsReady(nativeHandle)
    }

    suspend fun generate(prompt: String, maxTokens: Int = 256): String {
        if (!_isReady.value || nativeHandle == 0L) {
            return ""
        }
        _isGenerating.value = true
        return try {
            withContext(Dispatchers.IO) {
                nativeGenerate(nativeHandle, prompt, maxTokens, 0.1f)
            }
        } finally {
            _isGenerating.value = false
        }
    }

    fun free() {
        if (nativeHandle != 0L) {
            nativeFree(nativeHandle)
            nativeHandle = 0L
        }
        _isReady.value = false
        _isGenerating.value = false
    }

    private external fun nativeInit(modelPath: String, nCtx: Int, nThreads: Int): Long
    private external fun nativeFree(handle: Long)
    private external fun nativeGenerate(handle: Long, prompt: String, maxTokens: Int, temperature: Float): String
    private external fun nativeIsReady(handle: Long): Boolean

    companion object {
        init {
            System.loadLibrary("ruralhealthllm")
        }
    }
}
