package com.habitquest.app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.habitquest.app/widgets",
        ).setMethodCallHandler { call, result ->
            if (call.method != "writeSnapshot") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val schemaVersion = call.argument<Int>("schemaVersion")
            val snapshot = call.argument<String>("snapshot")
            if (schemaVersion != 1 || snapshot == null) {
                result.error("invalid_snapshot", "Unsupported widget snapshot", null)
                return@setMethodCallHandler
            }
            getSharedPreferences(WIDGET_PREFERENCES, Context.MODE_PRIVATE)
                .edit()
                .putString(WIDGET_SNAPSHOT, snapshot)
                .apply()
            val manager = AppWidgetManager.getInstance(this)
            val component = ComponentName(this, HabitQuestDailyWidgetProvider::class.java)
            val widgetIds = manager.getAppWidgetIds(component)
            HabitQuestDailyWidgetProvider.updateAll(this, manager, widgetIds)
            val habitComponent = ComponentName(this, HabitQuestHabitWidgetProvider::class.java)
            val habitWidgetIds = manager.getAppWidgetIds(habitComponent)
            HabitQuestHabitWidgetProvider.updateAll(this, manager, habitWidgetIds)
            result.success(null)
        }
    }

    companion object {
        const val WIDGET_PREFERENCES = "habitquest_widgets"
        const val WIDGET_SNAPSHOT = "snapshot_v1"
    }
}
