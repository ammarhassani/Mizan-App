package com.mizanapp.app.widgets

import android.content.Context
import android.widget.RemoteViews
import com.mizanapp.app.R

/** Up to 5 rows of Today's list, with Done and quick-adds, and how many more. */
class TodayWidget : MizanWidget() {
  override val name = R.string.widget_today_name

  override fun Context.render(s: Snapshot?, now: Long): RemoteViews {
    val v = RemoteViews(packageName, R.layout.widget_today)
    v.direction(R.id.root, s)
    v.setOnClickPendingIntent(R.id.root, openApp())
    paint(v, R.id.root, "setBackgroundColor", s) { wall }
    paint(v, R.id.message, "setTextColor", s) { ink }
    paint(v, R.id.more, "setTextColor", s) { inkSoft }

    val rows = s?.todayAt(now).orEmpty()
    // Past Fajr the list is yesterday's: the app has today's.
    val message = if (s != null && now >= s.todayUntil) s.strings.openApp else neutral(s, now)
    v.text(R.id.message, if (rows.isEmpty()) message else null)
    v.text(R.id.more, s?.strings?.more?.ifEmpty { null }?.takeIf { rows.isNotEmpty() })
    v.removeAllViews(R.id.rows) // the rows of the last draw
    val doneWord = s?.strings?.done.orEmpty()
    for (r in rows) {
      val row = RemoteViews(packageName, R.layout.widget_today_row)
      row.setTextViewText(R.id.row_title, r.title)
      paint(row, R.id.row_title, "setTextColor", s) { if (r.done) inkSoft else ink }
      val button = r.action?.let { doneWord to it } ?: r.add?.let { it.label to it.uri }
      if (button != null) {
        row.text(R.id.row_action, button.first)
        row.setOnClickPendingIntent(R.id.row_action, send(button.second))
        paint(row, R.id.row_action, "setBackgroundColor", s) { accent }
        paint(row, R.id.row_action, "setTextColor", s) { onAccent }
      } else if (r.done) {
        // A tick, in words: the row is done.
        row.text(R.id.row_state, doneWord)
        paint(row, R.id.row_state, "setTextColor", s) { inkSoft }
      }
      v.addView(R.id.rows, row)
    }
    return v
  }
}
