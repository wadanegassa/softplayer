package com.wadanegassa.softplayer

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class SoftPlayerWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.softplayer_widget).apply {
                setTextViewText(
                    R.id.widget_title,
                    widgetData.getString("title", "SoftPlayer") ?: "SoftPlayer",
                )
                setTextViewText(
                    R.id.widget_artist,
                    widgetData.getString("artist", "Nothing playing") ?: "Nothing playing",
                )
                val playing = widgetData.getBoolean("playing", false)
                setImageViewResource(
                    R.id.widget_play_pause,
                    if (playing) android.R.drawable.ic_media_pause
                    else android.R.drawable.ic_media_play,
                )

                val launchIntent = context.packageManager
                    .getLaunchIntentForPackage(context.packageName)
                val pending = PendingIntent.getActivity(
                    context,
                    0,
                    launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                setOnClickPendingIntent(R.id.widget_root, pending)
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
