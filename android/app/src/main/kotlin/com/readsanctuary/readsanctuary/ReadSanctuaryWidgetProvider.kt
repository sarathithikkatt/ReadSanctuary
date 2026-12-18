package com.readsanctuary.readsanctuary

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.graphics.BitmapFactory
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.io.File

class ReadSanctuaryWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        val flutterSharedPrefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.shelf_widget_layout)

            // Setup launch intent to open app on widget tap
            val pendingIntent = HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
            views.setOnClickPendingIntent(R.id.shelf_widget_root, pendingIntent)

            // Retrieve rendered shelf image path (from HomeWidgetPreferences or FlutterSharedPreferences fallback)
            val imagePath = widgetData.getString("shelf_widget_image", null)
                ?: flutterSharedPrefs.getString("flutter.shelf_widget_image", null)
                ?: widgetData.getString("flutter.shelf_widget_image", null)

            val shelfTitle = widgetData.getString("shelf_widget_title", null)
                ?: flutterSharedPrefs.getString("flutter.shelf_widget_title", null)
                ?: widgetData.getString("flutter.shelf_widget_title", null)
                ?: "ReadSanctuary"

            var hasValidImage = false
            if (!imagePath.isNullOrEmpty()) {
                val file = File(imagePath)
                if (file.exists()) {
                    val bitmap = BitmapFactory.decodeFile(imagePath)
                    if (bitmap != null) {
                        views.setImageViewBitmap(R.id.shelf_widget_image, bitmap)
                        views.setViewVisibility(R.id.shelf_widget_image, View.VISIBLE)
                        views.setViewVisibility(R.id.shelf_widget_fallback, View.GONE)
                        hasValidImage = true
                    }
                }
            }

            if (!hasValidImage) {
                views.setViewVisibility(R.id.shelf_widget_image, View.GONE)
                views.setViewVisibility(R.id.shelf_widget_fallback, View.VISIBLE)
            }

            views.setTextViewText(R.id.shelf_widget_title, shelfTitle)
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
