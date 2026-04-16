package com.ruralhealth.ai

import android.app.ActivityManager
import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    private val deviceChannelName = "rural_health_ai/device_info"
    private val llmChannelName = "rural_health_ai/llm"
    private val connectivityChannelName = "rural_health_ai/connectivity"
    private val llmEngine = LlmEngine()
    private val activityScope = CoroutineScope(SupervisorJob() + Dispatchers.Main)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
    }

    override fun onDestroy() {
        llmEngine.free()
        activityScope.cancel()
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, deviceChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceId" -> {
                        result.success(hashedDeviceId())
                    }
                    "getDeviceInfo" -> {
                        result.success(
                            hashMapOf(
                                "totalRAM" to totalRamMb(),
                                "availableRAM" to availableRamMb(),
                                "freeStorageMB" to freeStorageMb(),
                                "cpuCores" to Runtime.getRuntime().availableProcessors(),
                                "deviceId" to hashedDeviceId(),
                            )
                        )
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, llmChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "init" -> {
                        val modelPath = call.argument<String>("modelPath")
                        if (modelPath.isNullOrBlank()) {
                            result.error("invalid_args", "modelPath is required", null)
                            return@setMethodCallHandler
                        }
                        val nCtx = call.argument<Int>("nCtx") ?: 512
                        val nThreads = call.argument<Int>("nThreads") ?: minOf(4, Runtime.getRuntime().availableProcessors())
                        activityScope.launch {
                            try {
                                llmEngine.init(modelPath)
                                result.success(
                                    hashMapOf(
                                        "ready" to llmEngine.isReady.value,
                                        "nCtx" to nCtx,
                                        "nThreads" to nThreads,
                                    )
                                )
                            } catch (error: Throwable) {
                                result.error("llm_init_failed", error.message, null)
                            }
                        }
                    }
                    "generate" -> {
                        val prompt = call.argument<String>("prompt") ?: ""
                        val maxTokens = call.argument<Int>("maxTokens") ?: 256
                        activityScope.launch {
                            try {
                                result.success(llmEngine.generate(prompt, maxTokens))
                            } catch (error: Throwable) {
                                result.error("llm_generate_failed", error.message, null)
                            }
                        }
                    }
                    "isReady" -> result.success(llmEngine.isReady.value)
                    "free" -> {
                        llmEngine.free()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, connectivityChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStatus" -> result.success(connectivityStatus())
                    else -> result.notImplemented()
                }
            }
    }

    private fun totalRamMb(): Int {
        val manager = getSystemService(ACTIVITY_SERVICE) as ActivityManager
        val info = ActivityManager.MemoryInfo()
        manager.getMemoryInfo(info)
        return (info.totalMem / (1024 * 1024)).toInt()
    }

    private fun availableRamMb(): Int {
        val manager = getSystemService(ACTIVITY_SERVICE) as ActivityManager
        val info = ActivityManager.MemoryInfo()
        manager.getMemoryInfo(info)
        return (info.availMem / (1024 * 1024)).toInt()
    }

    private fun freeStorageMb(): Int {
        val directory = getExternalFilesDir(null) ?: filesDir
        return (directory.freeSpace / (1024 * 1024)).toInt()
    }

    private fun hashedDeviceId(): String {
        val androidId = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
        return sha256(androidId ?: Build.MODEL ?: "unknown-device")
    }

    private fun connectivityStatus(): String {
        val manager = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = manager.activeNetwork ?: return "offline"
        val capabilities = manager.getNetworkCapabilities(network) ?: return "offline"
        return when {
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> "wifi"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> "cellular"
            capabilities.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> "ethernet"
            else -> "unknown"
        }
    }

    private fun sha256(raw: String): String {
        val digest = MessageDigest.getInstance("SHA-256").digest(raw.toByteArray())
        return digest.joinToString("") { byte -> "%02x".format(byte) }
    }
}
