package com.mizanapp.app.widgets

import android.content.Context
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import com.mizanapp.app.R

/** The next prayer with a countdown, and the Hijri date; only the date while prayers are hidden. */
class PrayerWidget : MizanWidget() {
  override val name = R.string.widget_prayer_name

  override fun Context.render(s: Snapshot?, now: Long): RemoteViews {
    val v = RemoteViews(packageName, R.layout.widget_prayer)
    v.direction(R.id.root, s)
    v.setOnClickPendingIntent(R.id.root, openApp())
    paint(v, R.id.root, "setBackgroundColor", s) { wall }
    paint(v, R.id.name, "setTextColor", s) { ink }
    paint(v, R.id.countdown, "setTextColor", s) { accent }
    paint(v, R.id.hijri, "setTextColor", s) { inkSoft }

    val live = s?.takeUnless { it.expired(now) }
    val p = live?.nextPrayer(now)
    v.text(R.id.hijri, live?.hijri ?: neutral(s, now))
    v.text(R.id.name, p?.name)
    // ponytail: Chronometer writes digits in the device's locale, not the app's digit setting.
    v.setChronometer(R.id.countdown, SystemClock.elapsedRealtime() + ((p?.at ?: now) - now), null, p != null)
    v.setChronometerCountDown(R.id.countdown, true)
    v.setViewVisibility(R.id.countdown, if (p == null) View.GONE else View.VISIBLE)
    return v
  }
}
