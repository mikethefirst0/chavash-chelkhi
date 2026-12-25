package com.chuvash.chelkhe

import android.content.Context
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import com.google.ai.edge.litertlm.Backend
import com.google.ai.edge.litertlm.Engine
import com.google.ai.edge.litertlm.EngineConfig
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.InputStream
import java.net.URL
import java.security.MessageDigest
import java.util.concurrent.Executors
import javax.net.ssl.HttpsURLConnection

/** Only the pinned CPU bundle is accepted. Never execute an external file in place. */
object DeviceTutor {
    private const val NAME = "qwen3-0.6b-cv-8d42ab5.litertlm"
    private const val SIZE = 343490560L
    private const val HASH = "bf1aba9ce8d963124407353c6aa4cbf72eba78db21ae133de983eac672ce83e0"
    private const val SOURCE = "https://huggingface.co/litert-community/Qwen3-0.6B/resolve/8d42ab5f1db14cad987fac57aeb17d070f9e180d/Qwen3-0.6B_dynamic_wi4b32_afp32.litertlm"
    private val main = Handler(Looper.getMainLooper())
    private val executor = Executors.newSingleThreadExecutor()
    @Volatile private var phase = "idle"
    @Volatile private var progress = 0
    @Volatile private var cancelled = false
    @Volatile private var failure: String? = null
    private var checked = false
    private fun model(ctx: Context) = File(ctx.noBackupFilesDir, NAME)
    private fun ready(ctx: Context) = model(ctx).length() == SIZE
    private fun supported() = Build.SUPPORTED_ABIS.contains("arm64-v8a") && android.os.Process.is64Bit()

    @Suppress("DEPRECATION")
    fun attach(ctx: Context, messenger: BinaryMessenger) {
        MethodChannel(messenger, "chelkhe/device_tutor").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(mapOf("ready" to ready(ctx), "supported" to supported(),
                    "phase" to phase, "progress" to progress, "error" to failure))
                "cancel" -> { if (phase == "download") cancelled = true; result.success(null) }
                "remove" -> {
                    if (phase != "idle") result.error("busy", null, null)
                    else {
                        failure = null
                        result.success(!model(ctx).exists() || model(ctx).delete())
                    }
                }
                "download" -> {
                    if (phase != "idle" || !supported() || ready(ctx)) result.error("busy",null,null)
                    else { install(ctx, null); result.success(null) }
                }
                "ask" -> {
                    val prompt = call.argument<String>("prompt")
                    when {
                        phase != "idle" -> result.error("busy",null,null)
                        !ready(ctx) || !supported() -> result.error("missing",null,null)
                        prompt.isNullOrBlank() || prompt.length > 4500 -> result.error("length",null,null)
                        else -> {
                            phase = "infer"
                            executor.execute {
                                try {
                                    val reply = generate(ctx, prompt)
                                    main.post { result.success(reply) }
                                } catch (e: Throwable) {
                                    main.post { result.error("inference",null,null) }
                                } finally { phase = "idle" }
                            }
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        if (!checked && supported() && !ready(ctx) && phase == "idle") {
            checked = true
            val staged = ctx.externalMediaDirs.filterNotNull().map { File(it,NAME) }
                .firstOrNull { it.isFile && it.length() == SIZE }
            if (staged != null) install(ctx,staged)
        }
    }

    private fun install(ctx: Context, staged: File?) {
        phase = if (staged == null) "download" else "import"
        failure = null
        progress = 0
        cancelled = false
        executor.execute {
            val part = File(ctx.noBackupFilesDir, "$NAME.part")
            var connection: HttpsURLConnection? = null
            try {
                part.delete()
                require(ctx.noBackupFilesDir.usableSpace > SIZE + 100_000_000L)
                val input: InputStream = if (staged != null) staged.inputStream() else {
                    val http = URL(SOURCE).openConnection() as HttpsURLConnection
                    connection = http
                    http.connectTimeout = 15000
                    http.readTimeout = 30000
                    http.setRequestProperty("Accept-Encoding", "identity")
                    require(http.responseCode == 200 && http.url.protocol == "https")
                    http.inputStream
                }
                val digest = MessageDigest.getInstance("SHA-256")
                var size = 0L
                input.use { stream ->
                    part.outputStream().use { out ->
                        val bytes = ByteArray(131072)
                        while (!cancelled) {
                            val n = stream.read(bytes)
                            if (n < 0) break
                            size += n
                            require(size <= SIZE)
                            digest.update(bytes,0,n)
                            out.write(bytes,0,n)
                            progress = (100L * size / SIZE).toInt()
                        }
                    }
                }
                if (cancelled) return@execute
                val sha = digest.digest().joinToString("") { "%02x".format(it.toInt() and 255) }
                require(size == SIZE && sha == HASH && part.renameTo(model(ctx)))
                staged?.delete()
                Log.i("ChelkheTutor", "Bundle verified")
                if (staged != null) {
                    phase = "infer"
                    try {
                        val smoke = generate(ctx, "Ответь только числом: 17 + 25 = ?")
                        Log.i("ChelkheTutor", if (smoke.contains("42")) "Offline self-test passed" else "Offline inference returned text")
                    } catch (e: Throwable) {
                        Log.w("ChelkheTutor","Offline self-test failed: ${e.javaClass.simpleName}")
                        failure = "inference"
                    }
                }
            } catch (e: Exception) {
                if (!cancelled) failure = "install"
                Log.w("ChelkheTutor","Install failed: ${e.javaClass.simpleName}")
            } finally {
                connection?.disconnect()
                part.delete()
                phase = "idle"
            }
        }
    }

    private fun generate(ctx: Context, prompt: String): String {
        val cfg = EngineConfig(modelPath = model(ctx).absolutePath, backend = Backend.CPU(),
            maxNumTokens = 2048, cacheDir = ctx.cacheDir.absolutePath)
        return Engine(cfg).use { engine ->
            engine.initialize()
            engine.createConversation().use { chat ->
                chat.sendMessage("$prompt\n/no_think").toString()
                    .substringAfterLast("</think>").trim().also { require(it.isNotBlank()) }
            }
        }
    }
}
