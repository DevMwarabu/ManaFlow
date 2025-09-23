package com.example.manaflow_app

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetBackgroundIntent
import es.antonborri.home_widget.HomeWidgetProvider

class MealTrackerWidgetProvider: HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (widgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.meal_tracker_widget)

            val b = widgetData.getBoolean("track_b", false)
            val l = widgetData.getBoolean("track_l", false)
            val d = widgetData.getBoolean("track_d", false)

            views.setImageViewResource(R.id.chkBreakfast, if (b) android.R.drawable.checkbox_on_background else android.R.drawable.checkbox_off_background)
            views.setImageViewResource(R.id.chkLunch, if (l) android.R.drawable.checkbox_on_background else android.R.drawable.checkbox_off_background)
            views.setImageViewResource(R.id.chkDinner, if (d) android.R.drawable.checkbox_on_background else android.R.drawable.checkbox_off_background)

            val toggleB = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://toggle_tracker?type=breakfast"))
            val toggleL = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://toggle_tracker?type=lunch"))
            val toggleD = HomeWidgetBackgroundIntent.getBroadcast(context, Uri.parse("manaflow://toggle_tracker?type=dinner"))

            views.setOnClickPendingIntent(R.id.rowBreakfast, toggleB)
            views.setOnClickPendingIntent(R.id.rowLunch, toggleL)
            views.setOnClickPendingIntent(R.id.rowDinner, toggleD)

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
