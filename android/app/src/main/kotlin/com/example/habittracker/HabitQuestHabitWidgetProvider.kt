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

class HabitQuestHabitWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        updateAll(context, appWidgetManager, appWidgetIds)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        val editor = context
            .getSharedPreferences(WIDGET_CONFIGURATION, Context.MODE_PRIVATE)
            .edit()
        appWidgetIds.forEach { editor.remove(selectionKey(it)) }
        editor.apply()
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
            val views = RemoteViews(context.packageName, R.layout.single_habit_widget)
            val snapshot = context
                .getSharedPreferences(MainActivity.WIDGET_PREFERENCES, Context.MODE_PRIVATE)
                .getString(MainActivity.WIDGET_SNAPSHOT, null)
            val habits = parseHabits(snapshot)
            val selectedHabitId = context
                .getSharedPreferences(WIDGET_CONFIGURATION, Context.MODE_PRIVATE)
                .getString(selectionKey(widgetId), null)
            val habit = habits.firstOrNull { it.habitId == selectedHabitId }
                ?: habits.firstOrNull()
            if (habit == null) {
                views.setTextViewText(
                    R.id.habit_widget_title,
                    context.getString(R.string.widget_no_habit),
                )
                views.setTextViewText(
                    R.id.habit_widget_progress,
                    context.getString(R.string.widget_open_to_sync),
                )
                views.setProgressBar(R.id.habit_widget_progress_bar, 100, 0, false)
                views.setViewVisibility(R.id.habit_widget_streak, View.GONE)
                views.setViewVisibility(R.id.habit_widget_complete, View.GONE)
            } else {
                views.setTextViewText(R.id.habit_widget_title, habit.title)
                views.setTextViewText(
                    R.id.habit_widget_progress,
                    context.getString(R.string.widget_percent_complete, habit.percentage),
                )
                views.setProgressBar(
                    R.id.habit_widget_progress_bar,
                    100,
                    habit.percentage,
                    false,
                )
                views.setTextViewText(
                    R.id.habit_widget_streak,
                    context.resources.getQuantityString(
                        R.plurals.widget_day_streak,
                        habit.streak,
                        habit.streak,
                    ),
                )
                views.setViewVisibility(R.id.habit_widget_streak, View.VISIBLE)
                val completeRoute = habit.completeRoute
                if (completeRoute == null) {
                    views.setViewVisibility(R.id.habit_widget_complete, View.GONE)
                } else {
                    val completeIntent = Intent(context, MainActivity::class.java).apply {
                        action = Intent.ACTION_VIEW
                        data = Uri.parse("habitquest://app$completeRoute")
                        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                    }
                    val completePendingIntent = PendingIntent.getActivity(
                        context,
                        2001000 + widgetId,
                        completeIntent,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    )
                    views.setOnClickPendingIntent(
                        R.id.habit_widget_complete,
                        completePendingIntent,
                    )
                    views.setViewVisibility(R.id.habit_widget_complete, View.VISIBLE)
                }
            }
            val openIntent = Intent(context, MainActivity::class.java).apply {
                action = Intent.ACTION_VIEW
                data = Uri.parse("habitquest://app${habit?.openRoute ?: "/today"}")
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                1001000 + widgetId,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            views.setOnClickPendingIntent(R.id.habit_widget_root, pendingIntent)
            appWidgetManager.updateAppWidget(widgetId, views)
        }

        internal fun parseHabits(snapshot: String?): List<HabitSnapshot> {
            if (snapshot == null) return emptyList()
            return try {
                val root = JSONObject(snapshot)
                if (root.optInt("schemaVersion") != 1) return emptyList()
                val habits = root.getJSONArray("habits")
                List(habits.length()) { index ->
                    val habit = habits.getJSONObject(index)
                    HabitSnapshot(
                        habitId = habit.getString("habitId"),
                        title = habit.getString("title"),
                        percentage = (habit.getDouble("progress") * 100)
                            .toInt()
                            .coerceIn(0, 100),
                        streak = habit.getInt("streak"),
                        openRoute = habit.getString("openRoute"),
                        completeRoute = habit.optString("completeRoute")
                            .takeIf { it.isNotEmpty() && it != "null" },
                    )
                }
            } catch (_: Exception) {
                emptyList()
            }
        }

        internal fun selectionKey(widgetId: Int) = "habit_$widgetId"

        internal const val WIDGET_CONFIGURATION = "habitquest_widget_configuration"
    }
}

internal data class HabitSnapshot(
    val habitId: String,
    val title: String,
    val percentage: Int,
    val streak: Int,
    val openRoute: String,
    val completeRoute: String?,
)
