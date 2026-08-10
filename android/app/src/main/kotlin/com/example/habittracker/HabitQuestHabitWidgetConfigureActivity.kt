package com.habitquest.app

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.os.Bundle
import android.view.View
import android.view.ViewGroup
import android.widget.Button
import android.widget.LinearLayout
import android.widget.RadioButton
import android.widget.RadioGroup
import android.widget.TextView

class HabitQuestHabitWidgetConfigureActivity : Activity() {
    private var widgetId = AppWidgetManager.INVALID_APPWIDGET_ID

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setResult(RESULT_CANCELED)
        widgetId = intent.getIntExtra(
            AppWidgetManager.EXTRA_APPWIDGET_ID,
            AppWidgetManager.INVALID_APPWIDGET_ID,
        )
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        val snapshot = getSharedPreferences(
            MainActivity.WIDGET_PREFERENCES,
            MODE_PRIVATE,
        ).getString(MainActivity.WIDGET_SNAPSHOT, null)
        val habits = HabitQuestHabitWidgetProvider.parseHabits(snapshot)
        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(48, 48, 48, 48)
        }
        content.addView(TextView(this).apply {
            text = getString(R.string.widget_choose_habit_title)
            textSize = 22f
        })
        val choices = RadioGroup(this)
        habits.forEachIndexed { index, habit ->
            choices.addView(RadioButton(this).apply {
                id = View.generateViewId()
                tag = habit.habitId
                text = habit.title
                isChecked = index == 0
            })
        }
        content.addView(
            choices,
            LinearLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                0,
                1f,
            ),
        )
        content.addView(Button(this).apply {
            text = getString(R.string.widget_add)
            isEnabled = habits.isNotEmpty()
            setOnClickListener {
                val selected = choices.findViewById<RadioButton>(choices.checkedRadioButtonId)
                val habitId = selected?.tag as? String ?: return@setOnClickListener
                saveAndFinish(habitId)
            }
        })
        if (habits.isEmpty()) {
            content.addView(TextView(this).apply {
                text = getString(R.string.widget_open_to_sync)
            }, 1)
        }
        setContentView(content)
    }

    private fun saveAndFinish(habitId: String) {
        getSharedPreferences(
            HabitQuestHabitWidgetProvider.WIDGET_CONFIGURATION,
            MODE_PRIVATE,
        ).edit()
            .putString(HabitQuestHabitWidgetProvider.selectionKey(widgetId), habitId)
            .apply()
        val manager = AppWidgetManager.getInstance(this)
        HabitQuestHabitWidgetProvider.updateAll(this, manager, intArrayOf(widgetId))
        setResult(
            RESULT_OK,
            intent.putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
        )
        finish()
    }
}
