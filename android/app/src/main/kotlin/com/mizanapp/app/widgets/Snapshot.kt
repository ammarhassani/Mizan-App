package com.mizanapp.app.widgets

import org.json.JSONException
import org.json.JSONObject

/** One brightness of the app's palette, as ARGB ints. */
data class Palette(
    val wall: Int,
    val wallShade: Int,
    val ink: Int,
    val inkSoft: Int,
    val accent: Int,
    val onAccent: Int,
)

data class Strings(
    val next: String,
    val nothingDue: String,
    val openApp: String,
    val done: String,
    val more: String,
)

/** A timed card; [action] is its Done URI, null for a prayer or a critical dose. */
data class Entry(
    val from: Long,
    val until: Long,
    val title: String,
    val time: String,
    val kind: String,
    val action: String?,
)

data class Add(val label: String, val uri: String)

/** A row of Today's list: a Done URI or a quick-add, never both, neither for a dose. */
data class Row(val title: String, val done: Boolean, val action: String?, val add: Add?)

/** [time] is when it comes in, written in the app's digits. */
data class Prayer(val name: String, val at: Long, val time: String)

/**
 * The widget snapshot, version 1, that the app writes (lib/app/widget_snapshot.dart). Every word
 * and number in it is already in the user's language and digits. Times are epoch milliseconds.
 */
data class Snapshot(
    val rtl: Boolean,
    val builtAt: Long,
    val validUntil: Long,
    /**
     * The end of the Mizan day [today] is for (the next Fajr): past it the rows are yesterday's.
     * [validUntil] in a snapshot written before it was added.
     */
    val todayUntil: Long,
    val light: Palette,
    val dark: Palette,
    val strings: Strings,
    val next: List<Entry>,
    val today: List<Row>,
    val todayMore: Int,
    /** Null while prayers are hidden (Excused). */
    val prayer: Prayer?,
    val hijri: String,
    /** When [hijri] turns (Maghrib); [validUntil] in a snapshot written before it was added. */
    val hijriUntil: Long,
    /** The app's digit setting; false in a snapshot written before it was added. */
    val arabicDigits: Boolean,
) {
  companion object {
    /** Null for no snapshot, `''` (nothing set up), bad JSON or another version. */
    fun parse(json: String?): Snapshot? {
      if (json.isNullOrEmpty()) return null
      return try {
        val o = JSONObject(json)
        if (o.getInt("v") != 1) return null
        val palette = o.getJSONObject("palette")
        val strings = o.getJSONObject("strings")
        val next = o.getJSONArray("next")
        val today = o.getJSONArray("today")
        val validUntil = o.getLong("validUntil")
        Snapshot(
            rtl = o.getBoolean("rtl"),
            builtAt = o.getLong("builtAt"),
            validUntil = validUntil,
            todayUntil = o.optLong("todayUntil", validUntil),
            light = palette(palette.getJSONObject("light")),
            dark = palette(palette.getJSONObject("dark")),
            strings =
                Strings(
                    strings.getString("next"),
                    strings.getString("nothingDue"),
                    strings.getString("openApp"),
                    strings.getString("done"),
                    strings.getString("more"),
                ),
            next =
                List(next.length()) {
                  val e = next.getJSONObject(it)
                  Entry(
                      e.getLong("from"),
                      e.getLong("until"),
                      e.getString("title"),
                      e.getString("when"),
                      e.getString("kind"),
                      e.uri("action"),
                  )
                },
            today =
                List(today.length()) {
                  val r = today.getJSONObject(it)
                  Row(
                      r.getString("title"),
                      r.getBoolean("done"),
                      r.uri("action"),
                      r.optJSONObject("add")?.let { a -> a.uri("uri")?.let { Add(a.getString("label"), it) } },
                  )
                },
            todayMore = o.getInt("todayMore"),
            prayer =
                o.optJSONObject("prayer")?.let {
                  Prayer(it.getString("name"), it.getLong("at"), it.text("when").orEmpty())
                },
            hijri = o.getString("hijri"),
            hijriUntil = o.optLong("hijriUntil", validUntil),
            arabicDigits = o.optBoolean("arabicDigits", false),
        )
      } catch (e: JSONException) {
        null
      }
    }

    // Dart writes toARGB32(), unsigned: the low 32 bits are the colour.
    private fun palette(p: JSONObject) =
        Palette(
            p.getLong("wall").toInt(),
            p.getLong("wallShade").toInt(),
            p.getLong("ink").toInt(),
            p.getLong("inkSoft").toInt(),
            p.getLong("accent").toInt(),
            p.getLong("onAccent").toInt(),
        )

    // JSON null is null here, never the text "null".
    private fun JSONObject.text(key: String): String? = if (isNull(key)) null else getString(key)

    // A Done or quick-add only ever sends the app's own scheme (Task 4).
    private fun JSONObject.uri(key: String): String? = text(key)?.takeIf { it.startsWith("mizan://") }
  }
}

/**
 * The card a widget shows at [nowMs] (ruling R8): the first entry in list order whose window holds
 * now, else the soonest to start, else null. The list puts a prayer ahead of every entry its window
 * overlaps, so a prayer that holds now wins (red line 1).
 */
fun Snapshot.current(nowMs: Long): Entry? =
    next.firstOrNull { it.from <= nowMs && nowMs < it.until }
        ?: next.filter { it.from > nowMs }.minByOrNull { it.from }

/** Past [Snapshot.validUntil] a widget shows its neutral state. */
fun Snapshot.expired(nowMs: Long): Boolean = nowMs >= validUntil

/** Today's rows at [nowMs]: none once expired or past [Snapshot.todayUntil] (Fajr turned the day). */
fun Snapshot.todayAt(nowMs: Long): List<Row> =
    if (expired(nowMs) || nowMs >= todayUntil) emptyList() else today

/** The Hijri date at [nowMs]: null once expired or past [Snapshot.hijriUntil] (Maghrib turned it). */
fun Snapshot.hijriAt(nowMs: Long): String? = hijri.takeUnless { expired(nowMs) || nowMs >= hijriUntil }

/**
 * The prayer to count down to: [Snapshot.prayer], and once it has come in, the soonest prayer still
 * listed in `next` (the app may not publish again for hours). Null, the Hijri date only, while
 * prayers are hidden (Excused), once expired, or with none left.
 */
fun Snapshot.nextPrayer(nowMs: Long): Prayer? {
  if (prayer == null || expired(nowMs)) return null
  if (prayer.at > nowMs) return prayer
  return next
      .filter { it.kind == "prayer" && it.from > nowMs }
      .minByOrNull { it.from }
      ?.let { Prayer(it.title, it.from, it.time) }
}

/**
 * Whether the prayer widget counts down (ruling R10). A Chronometer writes the device's digits, so
 * only when [zeroDigit] (the device's) is the app's; and only before the adhan, never counting up
 * past it (red line 5). Otherwise the widget shows the prayer's time.
 */
fun countdown(zeroDigit: Char, arabicDigits: Boolean, nowMs: Long, atMs: Long): Boolean =
    zeroDigit == (if (arabicDigits) '\u0660' else '0') && nowMs < atMs

/** When what a widget shows next changes: the nearest start or end after now, or null. */
fun Snapshot.nextBoundary(nowMs: Long): Long? =
    (next.flatMap { listOf(it.from, it.until) } +
            listOfNotNull(validUntil, todayUntil, hijriUntil, prayer?.at))
        .filter { it > nowMs }
        .minOrNull()
