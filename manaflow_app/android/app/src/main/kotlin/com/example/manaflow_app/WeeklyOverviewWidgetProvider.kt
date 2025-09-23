package com.example.manaflow_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider

class WeeklyOverviewWidgetProvider: HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.weekly_overview_widget)

            val summary = widgetData.getString("week_summary", "Week overview unavailable")
            views.setTextViewText(R.id.weekSummary, summary)

            val openIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            views.setOnClickPendingIntent(R.id.widgetRoot, openIntent)

            val refreshIntent = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://refresh_weekly"))
            views.setOnClickPendingIntent(R.id.btnRefresh, refreshIntent)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
