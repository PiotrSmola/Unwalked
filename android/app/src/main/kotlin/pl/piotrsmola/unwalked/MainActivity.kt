package pl.piotrsmola.unwalked

import android.Manifest.permission.*
import android.content.Intent
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

class MainActivity : FlutterActivity() {
    private val journal by lazy { TrackJournal(this) }
    private var pending: MethodChannel.Result? = null
    private var startIntent: Intent? = null
    private var content: String? = null

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val messenger = engine.dartExecutor.binaryMessenger
        EventChannel(messenger, WalkService.CHANNEL + "/events").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
                    WalkService.listener = { sink.success(it) }
                    WalkService.live?.let { sink.success(it.status()) }
                }
                override fun onCancel(arguments: Any?) { WalkService.listener = null }
            }
        )
        MethodChannel(messenger, WalkService.CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "directory" -> result.success(noBackupFilesDir.path)
                    "status" -> result.success(WalkService.live?.status() ?: journal.read(false))
                    "snapshot" -> {
                        check(WalkService.live != null)
                        background(result) {
                            journal.read(true) + ("now" to android.os.SystemClock.elapsedRealtime())
                        }
                    }
                    "recover" -> {
                        check(WalkService.live == null)
                        background(result) { journal.read(true) }
                    }
                    "discard" -> {
                        check(WalkService.live == null)
                        journal.discard()
                        result.success(null)
                    }
                    "start" -> {
                        check(pending == null && WalkService.live == null && !journal.exists)
                        val intent = Intent(this, WalkService::class.java).setAction("start")
                            .putExtra("area", call.argument<String>("area"))
                            .putExtra("pl", call.argument<Boolean>("pl") == true)
                        val permissions = mutableListOf<String>()
                        if (!granted(ACCESS_FINE_LOCATION)) {
                            permissions.add(ACCESS_COARSE_LOCATION)
                            permissions.add(ACCESS_FINE_LOCATION)
                        }
                        if (Build.VERSION.SDK_INT >= 33 && !granted(POST_NOTIFICATIONS)) {
                            permissions.add(POST_NOTIFICATIONS)
                        }
                        if (permissions.isEmpty()) begin(intent, result)
                        else {
                            pending = result
                            startIntent = intent
                            requestPermissions(permissions.toTypedArray(), 50)
                        }
                    }
                    "pause", "resume", "stop" -> {
                        if (WalkService.live != null) {
                            startService(Intent(this, WalkService::class.java).setAction(call.method))
                        }
                        result.success(null)
                    }
                    "export", "import" -> {
                        check(pending == null)
                        val write = call.method == "export"
                        val intent = Intent(if (write) Intent.ACTION_CREATE_DOCUMENT else Intent.ACTION_OPEN_DOCUMENT)
                            .addCategory(Intent.CATEGORY_OPENABLE).setType("application/json")
                        if (write) {
                            intent.putExtra(Intent.EXTRA_TITLE, "unwalked.json")
                            content = call.arguments as String
                        }
                        pending = result
                        startActivityForResult(intent, if (write) 51 else 52)
                    }
                    "open" -> {
                        val uri = Uri.parse(call.arguments as String)
                        require(uri.scheme == "https")
                        startActivity(Intent(Intent.ACTION_VIEW, uri))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            } catch (_: Exception) {
                if (pending == result) pending = null
                result.error("unavailable", null, null)
            }
        }
    }

    private fun granted(permission: String) = checkSelfPermission(permission) == PackageManager.PERMISSION_GRANTED

    private fun begin(intent: Intent, result: MethodChannel.Result) {
        try {
            if (!granted(ACCESS_FINE_LOCATION)) return result.error("permission", null, null)
            if (!getSystemService(LocationManager::class.java).isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                return result.error("location", null, null)
            }
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(intent) else startService(intent)
            result.success(Build.VERSION.SDK_INT < 33 || granted(POST_NOTIFICATIONS))
        } catch (_: Exception) {
            result.error("location", null, null)
        }
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray) {
        super.onRequestPermissionsResult(code, permissions, results)
        if (code != 50) return
        val result = pending ?: return
        val intent = startIntent ?: return
        pending = null
        startIntent = null
        begin(intent, result)
    }

    private fun background(result: MethodChannel.Result, task: () -> Any) {
        Thread {
            try {
                val value = task()
                runOnUiThread { result.success(value) }
            } catch (_: Exception) {
                runOnUiThread { result.error("storage", null, null) }
            }
        }.start()
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != 51 && requestCode != 52) return
        val result = pending ?: return
        pending = null
        val json = content
        content = null
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) return result.success(null)
        background(result) {
            if (requestCode == 51) {
                requireNotNull(contentResolver.openOutputStream(uri, "wt")).use {
                    it.write(requireNotNull(json).toByteArray())
                }
                true
            } else {
                requireNotNull(contentResolver.openInputStream(uri)).use {
                    val bytes = ByteArrayOutputStream()
                    val buffer = ByteArray(16384)
                    while (true) {
                        val n = it.read(buffer)
                        if (n < 0) break
                        require(bytes.size() + n <= 16 * 1024 * 1024)
                        bytes.write(buffer, 0, n)
                    }
                    bytes.toString("UTF-8")
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(engine: FlutterEngine) {
        WalkService.listener = null
        super.cleanUpFlutterEngine(engine)
    }
}
