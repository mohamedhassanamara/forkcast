package com.hassan.forkcast

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import org.json.JSONException
import org.json.JSONObject
import java.text.NumberFormat
import java.util.Calendar
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/** What the app tells its widget: DaySnapshot.swift for Android. Stays on this phone. */
data class DaySnapshot(val day: Int, val target: Double, val eaten: Double, val protein: Double, val proteinTarget: Double, val line: String) {
    private val left get() = target - eaten

    /** Within 5% over is on target, as in the app. */
    private val onTarget get() = left <= 0 && eaten <= target * 1.05
    val number: String get() = NumberFormat.getIntegerInstance().format((if (onTarget) eaten else abs(left)).roundToInt())
    val unit get() = if (onTarget) "on target" else if (left >= 0) "kcal left" else "kcal over"
    val progress get() = share(eaten, target)
    val proteinProgress get() = share(protein, proteinTarget)
    private val proteinLeft get() = max(0.0, proteinTarget - protein).roundToInt()
    val proteinLine get() = if (proteinLeft > 0) "$proteinLeft g protein left" else "Protein reached"
    val spoken get() = "$number $unit. $proteinLine. $line."

    private fun share(part: Double, whole: Double) = if (whole <= 0) 0.0 else min(1.0, max(0.0, part / whole))

    /** The same person on a new day: the plate is empty again. */
    fun today(): DaySnapshot {
        val c = Calendar.getInstance()
        val today = c.get(Calendar.YEAR) * 10000 + (c.get(Calendar.MONTH) + 1) * 100 + c.get(Calendar.DAY_OF_MONTH)
        return if (today == day) this else copy(day = today, eaten = 0.0, protein = 0.0, line = "A fresh plate")
    }

    companion object {
        private const val KEY = "day"
        private fun store(context: Context) = context.getSharedPreferences("widget", Context.MODE_PRIVATE)

        fun save(context: Context, json: String?) = store(context).edit().putString(KEY, json).apply()

        /** Null until the app has been set up. */
        fun load(context: Context): DaySnapshot? = try {
            store(context).getString(KEY, null)?.let(::JSONObject)?.run {
                DaySnapshot(getInt("day"), getDouble("target"), getDouble("eaten"), getDouble("protein"), getDouble("proteinTarget"), getString("line"))
            }
        } catch (_: JSONException) {
            null
        }
    }
}

/** "Today's plate" on the home screen: the plate alone, or with protein and buttons when there is room. */
class DayWidget : AppWidgetProvider() {
    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action in listOf(NEW_DAY, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED)) refresh(context)
    }

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        ids.forEach { show(context, manager, it) }
        atMidnight(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, id: Int, options: Bundle) = show(context, manager, id)

    override fun onDisabled(context: Context) = context.getSystemService(AlarmManager::class.java).cancel(newDay(context))

    companion object {
        private const val NEW_DAY = "com.hassan.forkcast.NEW_DAY"

        /** Narrower than this there is only room for the plate. */
        private const val WIDE = 220

        fun publish(context: Context, json: String?) {
            DaySnapshot.save(context, json)
            refresh(context)
        }

        private fun refresh(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, DayWidget::class.java))
            if (ids.isEmpty()) return
            ids.forEach { show(context, manager, it) }
            atMidnight(context)
        }

        private fun show(context: Context, manager: AppWidgetManager, id: Int) {
            val day = DaySnapshot.load(context)?.today()
            val views = when {
                day == null -> RemoteViews(context.packageName, R.layout.widget_empty).apply { setOnClickPendingIntent(R.id.widget, open(context, null)) }
                // The launcher picks the one that fits, also while resizing.
                Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
                    RemoteViews(mapOf(SizeF(100f, 100f) to plate(context, day, false), SizeF(WIDE.toFloat(), 100f) to plate(context, day, true)))
                else -> plate(context, day, manager.getAppWidgetOptions(id).getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH) >= WIDE)
            }
            manager.updateAppWidget(id, views)
        }

        private fun plate(context: Context, day: DaySnapshot, wide: Boolean) =
            RemoteViews(context.packageName, if (wide) R.layout.widget_wide else R.layout.widget_plate).apply {
                setInt(R.id.plate, "setImageLevel", (day.progress * 10000).roundToInt())
                setTextViewText(R.id.number, day.number)
                setTextViewText(R.id.unit, day.unit)
                setContentDescription(R.id.dish, day.spoken)
                setOnClickPendingIntent(R.id.widget, open(context, "log"))
                if (!wide) return@apply
                setTextViewText(R.id.line, day.line)
                setTextViewText(R.id.protein_line, day.proteinLine)
                setProgressBar(R.id.protein, 1000, (day.proteinProgress * 1000).roundToInt(), false)
                setViewVisibility(R.id.protein, if (day.proteinTarget > 0) View.VISIBLE else View.GONE)
                setOnClickPendingIntent(R.id.log, open(context, "log"))
                setOnClickPendingIntent(R.id.paste, open(context, "paste"))
            }

        private fun open(context: Context, link: String?): PendingIntent {
            val intent = Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            if (link != null) intent.setAction(Intent.ACTION_VIEW).data = Uri.parse("forkcast://$link") else intent.action = Intent.ACTION_MAIN
            return PendingIntent.getActivity(context, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        }

        private fun newDay(context: Context) =
            PendingIntent.getBroadcast(context, 0, Intent(context, DayWidget::class.java).setAction(NEW_DAY), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

        /** Empties the plate when the day is over. Doesn't wake the phone: nobody is looking. */
        private fun atMidnight(context: Context) {
            val midnight = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_MONTH, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 1)
            }
            context.getSystemService(AlarmManager::class.java).set(AlarmManager.RTC, midnight.timeInMillis, newDay(context))
        }
    }
}
