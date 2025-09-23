package com.example.manaflow_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class NextMealWidgetProvider: HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.next_meal_widget)

            val title = widgetData.getString("next_title", "Next Meal")
            val typeRaw = widgetData.getString("next_type", "") ?: ""
            val type = typeRaw.replaceFirstChar { if (it.isLowerCase()) it.titlecase() else it.toString() }
            val countdown = widgetData.getString("next_countdown", "")

            views.setTextViewText(R.id.nextMealType, type)
            views.setTextViewText(R.id.nextMealTitle, title)
            if (countdown.isNullOrBlank()) {
                views.setViewVisibility(R.id.countdown, View.GONE)
            } else {
                views.setViewVisibility(R.id.countdown, View.VISIBLE)
                views.setTextViewText(R.id.countdown, countdown)
            }

            val openIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            views.setOnClickPendingIntent(R.id.widgetRoot, openIntent)

            val refreshIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://refresh_next"))
            views.setOnClickPendingIntent(R.id.btnRefresh, refreshIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
