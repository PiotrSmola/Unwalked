package pl.piotrsmola.unwalked

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

/** Only this private file contains precise coordinates. A partial last write is ignored. */
class TrackJournal(context: Context) {
    private val file = File(context.noBackupFilesDir, "walk.ndjson")
    val exists get() = file.exists()

    fun create(id: String, area: String, start: Long) {
        check(file.createNewFile())
        file.writeText(JSONObject().put("id", id).put("area", area).put("start", start).toString() + "\n")
    }

    fun append(duration: Long, point: List<Number>? = null) {
        val record = JSONObject().put("duration", duration)
        if (point != null) record.put("point", JSONArray(point))
        file.appendText(record.toString() + "\n")
    }

    fun read(includePoints: Boolean): Map<String, Any> {
        if (!exists) return mapOf("state" to "idle")
        val fixes = mutableListOf<List<Number>>()
        var duration = 0L
        file.bufferedReader().use { reader ->
            val start = JSONObject(reader.readLine() ?: error("No header"))
            if (includePoints) {
                reader.lineSequence().forEach { line ->
                    val event = runCatching { JSONObject(line) }.getOrNull() ?: return@forEach
                    duration = event.getLong("duration")
                    event.optJSONArray("point")?.let { p ->
                        fixes.add(listOf(p.getDouble(0), p.getDouble(1), p.getLong(2), p.getDouble(3), p.getInt(4)))
                    }
                }
            }
            return mapOf(
                "state" to "draft", "id" to start.getString("id"), "area" to start.getString("area"),
                "start" to start.getLong("start"), "duration" to duration, "fixes" to fixes
            )
        }
    }

    fun discard() {
        check(!exists || file.delete())
    }
}
