package com.gh.deck.kiosk

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.provider.Settings
import com.gh.deck.pigeon.KioskApi

class KioskApiImpl(private val context: Context) : KioskApi {
    // Without a chosen launcher this resolves to Android's own chooser. Needs the HOME entry under <queries> in the manifest.
    override fun isDefaultLauncher(): Boolean {
        val home = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
        return context.packageManager.resolveActivity(home, PackageManager.MATCH_DEFAULT_ONLY)?.activityInfo?.packageName == context.packageName
    }

    override fun openLauncherSettings() = try {
        start(Settings.ACTION_HOME_SETTINGS)
    } catch (_: ActivityNotFoundException) {
        start(Settings.ACTION_SETTINGS)
    }

    // Started from the application context, so it needs a task of its own.
    private fun start(action: String) = context.startActivity(Intent(action).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
}
