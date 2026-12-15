package pl.piotrsmola.unwalked

import android.Manifest
import android.annotation.SuppressLint
import android.app.*
import android.content.Intent
import android.content.pm.PackageManager
import android.location.*
import android.os.*
import java.util.UUID

class WalkService : Service(), LocationListener {
    companion object {
        const val CHANNEL = "pl.piotrsmola.unwalked/walk"
        private const val NOTICE = 17
        var live: WalkService? = null
            private set
        var listener: ((Map<String, Any>) -> Unit)? = null
    }

    private val manager by lazy { getSystemService(LocationManager::class.java) }
    private val journal by lazy { TrackJournal(this) }
    private val clock = Handler(Looper.getMainLooper())
    private var area = ""
    private var walkId = ""
    private var pl = true
    private var paused = false
    private var elapsed = 0L
    private var since = 0L
    private var segment = 0
    private var previous: Location? = null
    private var distance = 0.0
    private fun now() = SystemClock.elapsedRealtime()
    private fun duration() = elapsed + if (paused) 0L else now() - since

    fun status(): Map<String, Any> {
        val p = previous
        return buildMap {
            put("state", if (paused) "paused" else "recording")
            put("area", area)
            put("id", walkId)
            put("duration", duration())
            put("distance", (distance * 1000).toLong())
            if (p != null && now() - p.elapsedRealtimeNanos / 1000000 <= 20000) {
                put("accuracy", p.accuracy.toDouble())
                put("lat", p.latitude)
                put("lon", p.longitude)
            }
        }
    }

    private val tick = object : Runnable {
        override fun run() {
            if (live != this@WalkService) return
            if (checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED ||
                (!paused && !manager.isProviderEnabled(LocationManager.GPS_PROVIDER))) {
                finish("location")
                return
            }
            listener?.invoke(status())
            clock.postDelayed(this, 1000)
        }
    }

    @Suppress("DEPRECATION")
    private fun notice(): Notification {
        fun action(command: String) = PendingIntent.getService(
            this, command.hashCode(), Intent(this, WalkService::class.java).setAction(command),
            PendingIntent.FLAG_IMMUTABLE
        )
        val open = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_IMMUTABLE)
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel("walk", if (pl) "Spacer" else "Walk", NotificationManager.IMPORTANCE_LOW)
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
            Notification.Builder(this, "walk")
        } else Notification.Builder(this)
        val title = if (paused) {
            if (pl) "Spacer wstrzymany" else "Walk paused"
        } else if (pl) "Trwa spacer" else "Recording walk"
        return builder.setSmallIcon(R.drawable.walk).setContentTitle("Unwalked · $title")
            .setOngoing(true).setContentIntent(open).setOnlyAlertOnce(true)
            .setUsesChronometer(!paused).setWhen(System.currentTimeMillis() - duration())
            .addAction(0, if (paused) (if (pl) "Wznów" else "Resume") else (if (pl) "Pauza" else "Pause"),
                action(if (paused) "resume" else "pause"))
            .addAction(0, if (pl) "Zakończ" else "Stop", action("stop")).build()
    }

    @SuppressLint("MissingPermission")
    private fun listen() {
        check(manager.isProviderEnabled(LocationManager.GPS_PROVIDER))
        manager.requestLocationUpdates(LocationManager.GPS_PROVIDER, 3000L, 2f, this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val command = intent?.action
        if (live == null && (command != "start" || journal.exists)) {
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            when (command) {
                "start" -> if (live == null) {
                    area = intent.getStringExtra("area") ?: error("Missing area")
                    pl = intent.getBooleanExtra("pl", true)
                    since = now()
                    startForeground(NOTICE, notice())
                    walkId = UUID.randomUUID().toString()
                    journal.create(walkId, area, System.currentTimeMillis())
                    live = this
                    listen()
                    clock.post(tick)
                }
                "pause" -> if (!paused) {
                    elapsed = duration()
                    paused = true
                    manager.removeUpdates(this)
                    previous = null
                    journal.append(elapsed)
                    startForeground(NOTICE, notice())
                }
                "resume" -> if (paused) {
                    since = now()
                    segment++
                    paused = false
                    listen()
                    startForeground(NOTICE, notice())
                }
                "stop" -> finish()
            }
            if (live == this) listener?.invoke(status())
        } catch (_: Exception) {
            finish("location")
        }
        return START_NOT_STICKY
    }

    override fun onLocationChanged(p: Location) {
        val t = p.elapsedRealtimeNanos / 1000000
        if (live != this || paused || t < since || !p.hasAccuracy()) return
        previous?.let { last ->
            val dt = t - last.elapsedRealtimeNanos / 1000000
            val d = last.distanceTo(p)
            if (last.accuracy <= 20 && p.accuracy <= 20 && dt in 1..20000 &&
                d >= 2 && d <= dt * 0.003 + 1) distance += d
        }
        previous = p
        try {
            journal.append(duration(), listOf(p.latitude, p.longitude, t, p.accuracy, segment))
            listener?.invoke(status())
        } catch (_: Exception) {
            finish("storage")
        }
    }

    override fun onProviderDisabled(provider: String) {
        if (!paused && live == this) finish("location")
    }
    override fun onProviderEnabled(provider: String) {}
    @Deprecated("Required below API 29")
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}

    private fun finish(reason: String? = null) {
        if (live == this) {
            live = null
            runCatching { journal.append(duration()) }
        }
        clock.removeCallbacks(tick)
        runCatching { manager.removeUpdates(this) }
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        listener?.invoke(mapOf("state" to (if (journal.exists) "draft" else "idle"), "error" to (reason ?: "")))
    }
    override fun onDestroy() {
        if (live == this) finish()
        super.onDestroy()
    }
    override fun onBind(intent: Intent?) = null
}
