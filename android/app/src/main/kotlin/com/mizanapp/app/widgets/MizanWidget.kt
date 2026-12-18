package com.mizanapp.app.widgets

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.res.Configuration
import android.net.Uri
import android.os.Build
import android.view.View
import android.widget.RemoteViews
import com.mizanapp.app.MainActivity
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

/**
 * A Mizan home-screen widget: draws the snapshot the app saved under `snapshot` (Task 3), then arms
 * one inexact alarm to draw again when what it shows changes. Its words and colours all come from
 * the snapshot; without one it shows its picker name, and a tap opens the app.
 */
abstract class MizanWidget : HomeWidgetProvider() {
  /** The picker name, shown when there is no snapshot at all. */
  abstract val name: Int

  /** The widget at [now] from [s], which may be null or expired (the neutral state). */
  abstract fun Context.render(s: Snapshot?, now: Long): RemoteViews

  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
      widgetData: SharedPreferences,
  ) {
    val now = System.currentTimeMillis()
    val s = Snapshot.parse(widgetData.getString("snapshot", null))
    for (id in appWidgetIds) appWidgetManager.updateAppWidget(id, context.render(s, now))
    rearm(context, appWidgetManager, s?.nextBoundary(now), adhan = s?.nextPrayer(now)?.at)
  }

  /**
   * One alarm per provider, replaced on every draw: inexact, except at the [adhan] when exact
   * alarms are already allowed (granted for doses), so no countdown runs past it. No new
   * permission, no prompt (R10).
   */
  private fun rearm(context: Context, manager: AppWidgetManager, at: Long?, adhan: Long?) {
    val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
    val intent =
        Intent(context, javaClass)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
    val alarm =
        PendingIntent.getBroadcast(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    val alarms = context.getSystemService(AlarmManager::class.java)
    // RTC, not RTC_WAKEUP: a widget nobody can see waits for the screen. A window, not set(),
    // which may defer by 3/4 of the wait: a countdown would run past its prayer that long.
    when {
      at == null || ids.isEmpty() -> alarms.cancel(alarm)
      at == adhan && (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) ->
          try {
            alarms.setExact(AlarmManager.RTC, at, alarm)
          } catch (e: SecurityException) {
            // Revoked between the check and the call: inexact, never a crash in onUpdate.
            alarms.setWindow(AlarmManager.RTC, at, WINDOW, alarm)
          }
      else -> alarms.setWindow(AlarmManager.RTC, at, WINDOW, alarm)
    }
  }

  private companion object {
    const val WINDOW = 10 * 60_000L // the shortest window Android allows
  }

  /** What a widget says when it has nothing to show. */
  protected fun Context.neutral(s: Snapshot?, now: Long): String =
      when {
        s == null -> getString(name)
        s.expired(now) -> s.strings.openApp
        else -> s.strings.nothingDue
      }

  protected fun Context.openApp(): PendingIntent =
      HomeWidgetLaunchIntent.getActivity(this, MainActivity::class.java)

  /** A Done or quick-add: [uri] goes to the app's widgetCallback without opening it. */
  protected fun Context.send(uri: String): PendingIntent =
      HomeWidgetBackgroundIntent.getBroadcast(this, Uri.parse(uri))

  /** Sets the direction of [root] from the snapshot's language, not the device's. */
  protected fun RemoteViews.direction(root: Int, s: Snapshot?) {
    if (s == null) return
    setInt(
        root,
        "setLayoutDirection",
        if (s.rtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
    )
  }

  /**
   * Calls [method] on [id] with a palette colour, light or dark as the system is. From Android 12
   * the launcher picks, so a switch to dark mode needs no redraw.
   */
  protected fun Context.paint(
      v: RemoteViews,
      id: Int,
      method: String,
      s: Snapshot?,
      pick: Palette.() -> Int,
  ) {
    if (s == null) return // no palette: the layout's theme colours
    if (Build.VERSION.SDK_INT >= 31) {
      v.setColorInt(id, method, s.light.pick(), s.dark.pick())
    } else {
      val night =
          resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
              Configuration.UI_MODE_NIGHT_YES
      v.setInt(id, method, (if (night) s.dark else s.light).pick())
    }
  }

  /**
   * Shows [text] in [id], or hides it when null. Every render sets every view: a launcher re-applies
   * an update onto the views it already shows, so a Done (and its URI) or a prayer name left visible
   * by an earlier draw would stay.
   */
  protected fun RemoteViews.text(id: Int, text: CharSequence?) {
    setTextViewText(id, text ?: "")
    setViewVisibility(id, if (text == null) View.GONE else View.VISIBLE)
  }
}
