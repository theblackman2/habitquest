package com.habitquest.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject

class HabitQuestDailyWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    companion object {
        fun updateAll(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetIds: IntArray,
        ) {
            appWidgetIds.forEach { widgetId ->
                update(context, appWidgetManager, widgetId)
            }
        }

        private fun update(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int,
        ) {
            val views = RemoteViews(context.packageName, R.layout.daily_progress_widget)
            val snapshot = context
                .getSharedPreferences(MainActivity.WIDGET_PREFERENCES, Context.MODE_PRIVATE)
                .getString(MainActivity.WIDGET_SNAPSHOT, null)
            val daily = parseDaily(snapshot)
            if (daily == null) {
                views.setTextViewText(
                    R.id.widget_progress_text,
                    context.getString(R.string.widget_open_to_sync),
                )
                views.setProgressBar(R.id.widget_progress_bar, 100, 0, false)
                views.setViewVisibility(R.id.widget_count_text, View.GONE)
            } else {
                views.setTextViewText(
                    R.id.widget_progress_text,
                    context.getString(R.string.widget_percent_complete, daily.percentage),
                )
                views.setTextViewText(
                    R.id.widget_count_text,
                    context.resources.getQuantityString(
                        R.plurals.widget_habits_completed,
                        daily.total,
                        daily.completed,
                        daily.total,
                    ),
                )
                views.setProgressBar(
                    R.id.widget_progress_bar,
                    100,
                    daily.percentage.coerceIn(0, 100),
                    false,
                )
                views.setViewVisibility(R.id.widget_count_text, View.VISIBLE)
            }
            val openIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("habitquest://app/today")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                1000001,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            appWidgetManager.updateAppWidget(widgetId, views)
        }

        private fun parseDaily(snapshot: String?): DailySnapshot? {
            if (snapshot == null) return null
            return try {
                val root = JSONObject(snapshot)
                if (root.optInt("schemaVersion") != 1) return null
                val daily = root.getJSONObject("daily")
                DailySnapshot(
                    completed = daily.getInt("completedHabits"),
                    total = daily.getInt("totalHabits"),
                    percentage = daily.getInt("percentage"),
                )
            } catch (_: Exception) {
                null
            }
        }
    }
}

private data class DailySnapshot(
    val completed: Int,
    val total: Int,
    val percentage: Int,
)
