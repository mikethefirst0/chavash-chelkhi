package com.chuvash.chelkhe

import io.flutter.embedding.android.FlutterActivity
import android.app.Activity
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private data class Transfer(val file: File, val result: MethodChannel.Result, val code: Int)
    private var pending: Transfer? = null
    private val save = 4821
    private val open = 4822

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceTutor.attach(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chelkhe/documents")
            .setMethodCallHandler { call, result ->
                val code = when (call.method) {
                    "save" -> save
                    "open" -> open
                    else -> return@setMethodCallHandler result.notImplemented()
                }
                if (pending != null) return@setMethodCallHandler result.error("busy", "Перенос уже начат", null)
                try {
                    val file = File(call.argument<String>("path")!!).canonicalFile
                    require(file.parentFile?.parentFile == cacheDir.canonicalFile &&
                        file.parentFile!!.name.startsWith("transfer_") && file.name == "progress.json")
                    val intent = Intent(if (code == save) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                        .addCategory(Intent.CATEGORY_OPENABLE)
                        .putExtra(Intent.EXTRA_LOCAL_ONLY, true)
                    intent.type = if (code == save) "application/json" else "*/*"
                    if (code == save) intent.putExtra(Intent.EXTRA_TITLE, "chelkhe-${System.currentTimeMillis()}.json")
                    pending = Transfer(file, result, code)
                    startActivityForResult(intent, code)
                } catch (e: Exception) {
                    pending = null
                    result.error("picker", e.message, null)
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        val job = pending
        if (job == null || job.code != requestCode) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        pending = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) return job.result.success(false)
        Thread {
            try {
                require(uri.scheme == "content")
                if (requestCode == save) {
                    requireNotNull(contentResolver.openOutputStream(uri, "wt")).use { out ->
                        job.file.inputStream().use { it.copyTo(out) }
                    }
                } else {
                    requireNotNull(contentResolver.openInputStream(uri)).use { input ->
                        job.file.outputStream().use { out ->
                            val buffer = ByteArray(32768)
                            var total = 0L
                            while (true) {
                                val n = input.read(buffer)
                                if (n < 0) break
                                total += n
                                require(total <= 32L * 1024 * 1024) { "Файл больше 32 МБ" }
                                out.write(buffer, 0, n)
                            }
                        }
                    }
                }
                runOnUiThread { job.result.success(true) }
            } catch (e: Exception) {
                runOnUiThread { job.result.error("document", e.message, null) }
            }
        }.start()
    }
}
