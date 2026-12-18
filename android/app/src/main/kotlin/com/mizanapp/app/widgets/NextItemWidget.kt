package com.mizanapp.app.widgets

import android.content.Context
import android.widget.RemoteViews
import com.mizanapp.app.R

/** The next item and its time, with Done; a prayer or a critical dose has none. */
class NextItemWidget : MizanWidget() {
  override val name = R.string.widget_next_name

  override fun Context.render(s: Snapshot?, now: Long): RemoteViews {
    val v = RemoteViews(packageName, R.layout.widget_next)
    v.direction(R.id.root, s)
    v.setOnClickPendingIntent(R.id.root, openApp())
    paint(v, R.id.root, "setBackgroundColor", s) { wall }
    paint(v, R.id.label, "setTextColor", s) { inkSoft }
    paint(v, R.id.title, "setTextColor", s) { ink }
    paint(v, R.id.time, "setTextColor", s) { inkSoft }
    paint(v, R.id.done, "setBackgroundColor", s) { accent }
    paint(v, R.id.done, "setTextColor", s) { onAccent }

    val live = s?.takeUnless { it.expired(now) }
    val e = live?.current(now)
    val done = e?.action
    v.text(R.id.label, live?.strings?.next?.takeIf { e != null })
    v.text(R.id.title, e?.title ?: neutral(s, now))
    v.text(R.id.time, e?.time)
    v.text(R.id.done, live?.strings?.done?.takeIf { done != null })
    if (done != null) v.setOnClickPendingIntent(R.id.done, send(done))
    return v
  }
}
