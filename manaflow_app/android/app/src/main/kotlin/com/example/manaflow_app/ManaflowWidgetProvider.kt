package com.example.manaflow_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetBackgroundIntent

class ManaflowWidgetProvider: HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.manaflow_widget)

            val title = widgetData.getString("meal_title", "Today's Meal")
            val typeRaw = widgetData.getString("meal_type", "") ?: ""
            val type = typeRaw.replaceFirstChar { if (it.isLowerCase()) it.titlecase() else it.toString() }
            val isDetox = widgetData.getBoolean("meal_detox", false)

            views.setTextViewText(R.id.mealTitle, title)
            views.setTextViewText(R.id.mealType, type)
            views.setViewVisibility(R.id.detoxBadge, if (isDetox) View.VISIBLE else View.GONE)

            // Tap opens the app
            val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            views.setOnClickPendingIntent(R.id.widgetRoot, pendingIntent)

            // Refresh button triggers background update broadcast (use a Uri payload)
            val refreshIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://refresh"))
            views.setOnClickPendingIntent(R.id.btnRefresh, refreshIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
