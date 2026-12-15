package com.gh.deck.settings

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import com.gh.deck.pigeon.AppSettingsApi

class AppSettingsApiImpl(private val context: Context) : AppSettingsApi {
    // Some ROMs have no per-app notification screen; App info, which every Android build has, links to notifications too.
    override fun openNotificationSettings() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            try {
                start(Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, context.packageName))
                return
            } catch (_: ActivityNotFoundException) {
                // Falls back to App info below.
            }
        }
        start(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", context.packageName, null)))
    }

    // Started from the application context, so it needs a task of its own.
    private fun start(intent: Intent) = context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
}
