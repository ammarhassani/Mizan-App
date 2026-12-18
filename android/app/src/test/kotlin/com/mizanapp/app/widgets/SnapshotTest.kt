package com.mizanapp.app.widgets

import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SnapshotTest {
  // Midnight of some day; the times below are its clock times.
  private val day = 1_800_000_000_000L - 1_800_000_000_000L % 86_400_000L

  private fun at(h: Int, m: Int = 0) = day + (h * 60L + m) * 60_000L

  private fun entry(
      from: Long,
      until: Long,
      title: String,
      kind: String = "habit",
      action: String? = "mizan://widget/done?item=$title",
      time: String = "",
  ) =
      JSONObject()
          .put("from", from)
          .put("until", until)
          .put("title", title)
          .put("when", time)
          .put("kind", kind)
          .put("action", action ?: JSONObject.NULL)

  private fun palette(ink: Long) =
      JSONObject()
          .put("wall", 0xFFF5EFE6)
          .put("wallShade", 0xFFE9DFD0)
          .put("ink", ink)
          .put("inkSoft", 0xFF5C5248)
          .put("accent", 0xFF8A4B2A)
          .put("onAccent", 0xFFFFFFFF)

  private fun snapshot(
      next: List<JSONObject> = emptyList(),
      prayer: JSONObject? = JSONObject().put("name", "Asr").put("at", at(15, 30)).put("when", "١٥:٣٠"),
      v: Int = 1,
      arabicDigits: Boolean? = null,
      todayUntil: Long? = null,
      hijriUntil: Long? = null,
  ) =
      JSONObject()
          .put("v", v)
          .apply { if (arabicDigits != null) put("arabicDigits", arabicDigits) }
          .apply { if (todayUntil != null) put("todayUntil", todayUntil) }
          .apply { if (hijriUntil != null) put("hijriUntil", hijriUntil) }
          .put("addedLater", JSONObject().put("x", 1)) // unknown: ignored
          .put("rtl", true)
          .put("builtAt", at(11))
          .put("validUntil", at(23))
          .put("palette", JSONObject().put("light", palette(0xFF2B2420)).put("dark", palette(0xFFF0E6D8)))
          .put(
              "strings",
              JSONObject()
                  .put("next", "التالي")
                  .put("nothingDue", "لا شيء الآن")
                  .put("openApp", "افتح ميزان")
                  .put("done", "تم")
                  .put("more", "+٢"),
          )
          .put("next", JSONArray(next))
          .put(
              "today",
              JSONArray()
                  .put(JSONObject().put("title", "Walk").put("done", false).put("action", "mizan://widget/done?item=walk").put("add", JSONObject.NULL))
                  .put(
                      JSONObject()
                          .put("title", "Water")
                          .put("done", false)
                          .put("action", JSONObject.NULL)
                          .put("add", JSONObject().put("label", "+250 ml").put("uri", "mizan://widget/add?item=water&amount=250")),
                  )
                  .put(JSONObject().put("title", "Reminder").put("done", true).put("action", JSONObject.NULL).put("add", JSONObject.NULL)),
          )
          .put("todayMore", 2)
          .put("prayer", prayer ?: JSONObject.NULL)
          .put("hijri", "٢٧ جمادى الآخرة ١٤٤٨")
          .toString()

  @Test
  fun `parses v1`() {
    val s = Snapshot.parse(snapshot(next = listOf(entry(at(12), at(13), "Walk"))))!!
    assertTrue(s.rtl)
    assertEquals(at(23), s.validUntil)
    // ARGB arrives unsigned (Dart toARGB32) and keeps its bits.
    assertEquals(0xFF2B2420.toInt(), s.light.ink)
    assertEquals(0xFFF0E6D8.toInt(), s.dark.ink)
    assertEquals(0xFFF5EFE6.toInt(), s.light.wall)
    assertEquals("تم", s.strings.done)
    assertEquals("+٢", s.strings.more)
    assertEquals(Entry(at(12), at(13), "Walk", "", "habit", "mizan://widget/done?item=Walk"), s.next.single())
    assertEquals(3, s.today.size)
    assertEquals("mizan://widget/done?item=walk", s.today[0].action)
    assertEquals(Add("+250 ml", "mizan://widget/add?item=water&amount=250"), s.today[1].add)
    assertTrue(s.today[2].done)
    assertEquals(2, s.todayMore)
    assertEquals(Prayer("Asr", at(15, 30), "١٥:٣٠"), s.prayer)
    assertFalse(s.arabicDigits) // absent (an older snapshot): Western
    assertTrue(Snapshot.parse(snapshot(arabicDigits = true))!!.arabicDigits)
    assertEquals("٢٧ جمادى الآخرة ١٤٤٨", s.hijri)
  }

  @Test
  fun `unknown version is null`() {
    assertNull(Snapshot.parse(snapshot(v = 2)))
    assertNull(Snapshot.parse(null))
    assertNull(Snapshot.parse("{not json"))
    assertNull(Snapshot.parse("{\"v\":1}"))
  }

  @Test
  fun `prayer wins the overlap`() {
    // The builder puts a prayer ahead of an earlier-starting item it overlaps.
    val s = Snapshot.parse(
        snapshot(
            next = listOf(
                entry(at(12), at(15), "Dhuhr", kind = "prayer", action = null),
                entry(at(11, 30), at(12, 30), "Habit"),
            ),
        ),
    )!!
    assertEquals("Habit", s.current(at(11, 45))?.title)
    assertEquals("Dhuhr", s.current(at(12, 10))?.title)
  }

  @Test
  fun `covering beats upcoming`() {
    // Dhuhr is gone; Asr overlaps the walk's end, so it is listed first.
    val s = Snapshot.parse(
        snapshot(
            next = listOf(
                entry(at(15), at(18), "Asr", kind = "prayer", action = null),
                entry(at(13), at(15, 30), "Walk"),
            ),
        ),
    )!!
    assertEquals("Walk", s.current(at(13, 5))?.title)
    assertEquals("Walk", s.current(at(12))?.title) // the soonest to start
    assertEquals("Asr", s.current(at(15, 10))?.title)
    assertNull(s.current(at(18)))
  }

  @Test
  fun `empty string is null`() {
    assertNull(Snapshot.parse(""))
  }

  @Test
  fun `expired snapshot shows the neutral state`() {
    val s = Snapshot.parse(snapshot())!!
    assertFalse(s.expired(at(23) - 1))
    assertTrue(s.expired(at(23)))
    assertNull(s.nextPrayer(at(23))) // no countdown from a stale snapshot
  }

  @Test
  fun `critical entry has no action`() {
    val s = Snapshot.parse(snapshot(next = listOf(entry(at(12), at(13), "Reminder", kind = "intake", action = null))))!!
    // JSON null, not the text "null": no Done button.
    assertNull(s.next.single().action)
    // Only our own scheme is ever sent (Android's optString gives "null").
    val odd = Snapshot.parse(
        snapshot(next = listOf(entry(at(12), at(13), "A", action = "null"), entry(at(12), at(13), "B", action = "https://x"))),
    )!!
    assertEquals(listOf(null, null), odd.next.map { it.action })
    assertNull(s.today[2].action)
    assertNull(s.today[2].add)
  }

  @Test
  fun `excused snapshot has no prayer`() {
    val s = Snapshot.parse(snapshot(prayer = null))!!
    assertNull(s.prayer)
    assertNull(s.nextPrayer(at(12))) // the prayer widget shows the Hijri date only
    assertEquals("٢٧ جمادى الآخرة ١٤٤٨", s.hijri)
    // Even with prayers listed in next: hidden means hidden.
    val listed = Snapshot.parse(
        snapshot(prayer = null, next = listOf(entry(at(15), at(18), "Asr", kind = "prayer", action = null))),
    )!!
    assertNull(listed.nextPrayer(at(12)))
  }

  @Test
  fun `after a prayer comes in the next listed one counts down`() {
    val s = Snapshot.parse(
        snapshot(
            prayer = JSONObject().put("name", "Asr").put("at", at(15)).put("when", "15:00"),
            next = listOf(
                entry(at(15), at(18), "Asr", kind = "prayer", action = null, time = "15:00"),
                entry(at(16), at(17), "Read"),
                entry(at(18), at(19, 30), "Maghrib", kind = "prayer", action = null, time = "18:00"),
            ),
        ),
    )!!
    assertEquals(Prayer("Asr", at(15), "15:00"), s.nextPrayer(at(12)))
    // Until the app publishes again, the snapshot still knows Maghrib.
    assertEquals(Prayer("Maghrib", at(18), "18:00"), s.nextPrayer(at(15, 5)))
    assertNull(s.nextPrayer(at(18))) // none listed after: the Hijri date only
  }

  @Test
  fun `next boundary is the nearest start or end`() {
    val s = Snapshot.parse(
        snapshot(next = listOf(entry(at(15), at(18), "Asr", kind = "prayer", action = null), entry(at(13), at(15, 30), "Walk"))),
    )!!
    assertEquals(at(13), s.nextBoundary(at(12)))
    assertEquals(at(15), s.nextBoundary(at(13)))
    assertEquals(at(15, 30), s.nextBoundary(at(15, 10))) // the walk's end
    assertEquals(at(18), s.nextBoundary(at(15, 30)))
    assertEquals(at(23), s.nextBoundary(at(18))) // validUntil
    assertNull(s.nextBoundary(at(23)))
  }

  @Test
  fun `the countdown shows only in the app's digits and before the prayer`() {
    val before = at(15) - 1
    // The device writes Western digits, the app Arabic ones: the time instead.
    assertFalse(countdown(zeroDigit = '0', arabicDigits = true, nowMs = before, atMs = at(15)))
    assertFalse(countdown(zeroDigit = '\u0660', arabicDigits = false, nowMs = before, atMs = at(15)))
    // The same digits: the countdown.
    assertTrue(countdown(zeroDigit = '\u0660', arabicDigits = true, nowMs = before, atMs = at(15)))
    assertTrue(countdown(zeroDigit = '0', arabicDigits = false, nowMs = before, atMs = at(15)))
    // Persian digits are not Arabic ones.
    assertFalse(countdown(zeroDigit = '\u06F0', arabicDigits = true, nowMs = before, atMs = at(15)))
    // From the adhan on, never a count up.
    assertFalse(countdown(zeroDigit = '0', arabicDigits = false, nowMs = at(15), atMs = at(15)))
    assertFalse(countdown(zeroDigit = '0', arabicDigits = false, nowMs = at(15, 5), atMs = at(15)))
  }

  @Test
  fun `today's rows end with the Mizan day`() {
    // The next Fajr ends the Mizan day the rows are for: 20:00 here, before
    // the snapshot's validUntil (23:00), which tomorrow's cards may set.
    val s = Snapshot.parse(snapshot(todayUntil = at(20)))!!
    assertEquals(at(20), s.todayUntil)
    assertEquals(3, s.todayAt(at(20) - 1).size)
    assertTrue(s.todayAt(at(20)).isEmpty()) // yesterday's list: the neutral line
    assertTrue(s.todayAt(at(23)).isEmpty())
    assertEquals(at(20), s.nextBoundary(at(19))) // redrawn then
    // An older snapshot, without the field: until validUntil, as before.
    val old = Snapshot.parse(snapshot())!!
    assertEquals(at(23), old.todayUntil)
    assertEquals(3, old.todayAt(at(23) - 1).size)
    assertTrue(old.todayAt(at(23)).isEmpty())
  }

  @Test
  fun `the Hijri date holds until Maghrib`() {
    val s = Snapshot.parse(snapshot(hijriUntil = at(17, 6)))!!
    assertEquals("٢٧ جمادى الآخرة ١٤٤٨", s.hijriAt(at(17, 5)))
    assertNull(s.hijriAt(at(17, 6))) // the next date is not known yet
    assertEquals(at(17, 6), s.nextBoundary(at(16)))
    val old = Snapshot.parse(snapshot())!!
    assertEquals(at(23), old.hijriUntil)
    assertEquals("٢٧ جمادى الآخرة ١٤٤٨", old.hijriAt(at(22)))
    assertNull(old.hijriAt(at(23))) // expired
  }
}
