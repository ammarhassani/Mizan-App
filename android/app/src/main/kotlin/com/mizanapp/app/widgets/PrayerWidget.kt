package com.mizanapp.app.widgets

import android.content.Context
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import com.mizanapp.app.R
import java.text.DecimalFormatSymbols
import java.util.Locale

/**
 * The next prayer with a countdown (or its time), and the Hijri date; only the date while prayers
 * are hidden.
 */
class PrayerWidget : MizanWidget() {
  override val name = R.string.widget_prayer_name

  override fun Context.render(s: Snapshot?, now: Long): RemoteViews {
    val v = RemoteViews(packageName, R.layout.widget_prayer)
    v.direction(R.id.root, s)
    v.setOnClickPendingIntent(R.id.root, openApp())
    paint(v, R.id.root, "setBackgroundColor", s) { wall }
    paint(v, R.id.name, "setTextColor", s) { ink }
    paint(v, R.id.countdown, "setTextColor", s) { accent }
    paint(v, R.id.time, "setTextColor", s) { accent }
    paint(v, R.id.hijri, "setTextColor", s) { inkSoft }

    val live = s?.takeUnless { it.expired(now) }
    val p = live?.nextPrayer(now)
    // Past Maghrib the date is the next one, unknown until the app publishes: only the prayer.
    v.text(R.id.hijri, s?.hijriAt(now) ?: neutral(s, now).takeIf { p == null })
    v.text(R.id.name, p?.name)
    // A Chronometer writes the device's digits: it counts down only in the app's (R10), else
    // the prayer's time, as the app wrote it.
    val zero = DecimalFormatSymbols.getInstance(Locale.getDefault()).zeroDigit
    val count = live != null && p != null && countdown(zero, live.arabicDigits, now, p.at)
    v.text(R.id.time, p?.time?.ifEmpty { null }?.takeUnless { count })
    v.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + ((p?.at ?: now) - now), null, count)
    v.setChronometerCountDown(R.id.countdown, true)
    v.setViewVisibility(R.id.countdown, if (count) View.VISIBLE else View.GONE)
    return v
  }
}
