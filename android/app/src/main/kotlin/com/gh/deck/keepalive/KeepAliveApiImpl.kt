package com.gh.deck.keepalive

import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import com.gh.deck.pigeon.KeepAliveApi
import com.gh.deck.pigeon.KeepAliveConfirmation
import com.gh.deck.pigeon.KeepAliveStatus
import com.gh.deck.pigeon.KeepAliveStep

class KeepAliveApiImpl(private val context: Context) : KeepAliveApi {
    private val preferences = context.getSharedPreferences("keep_alive", Context.MODE_PRIVATE)

    override fun read() = KeepAliveStatus(
        isColorOs = listOf("oppo", "oneplus", "realme").any { it.equals(Build.MANUFACTURER, ignoreCase = true) },
        isBatteryExempt = Build.VERSION.SDK_INT < Build.VERSION_CODES.M || context.getSystemService(PowerManager::class.java)
            ?.isIgnoringBatteryOptimizations(context.packageName) == true,
        isIntroDismissed = preferences.getBoolean("intro_dismissed", false),
        confirmedSteps = KeepAliveStep.entries.filter { preferences.getBoolean(it.name, false) }
    )

    override fun openAutoStartSettings(): Boolean {
        for (packageName in listOf("com.oplus.safecenter", "com.coloros.safecenter")) {
            for (path in listOf("permission.startup", "startupapp")) {
                if (tryStart(Intent().setClassName(packageName, "$packageName.$path.StartupAppListActivity"))) return true
            }
        }
        start(appInfo())
        return false
    }

    override fun openBatterySettings() {
        if (!tryStart(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))) start(appInfo())
    }

    override fun setConfirmation(step: KeepAliveStep, confirmation: KeepAliveConfirmation) {
        preferences.edit().putBoolean(step.name, confirmation == KeepAliveConfirmation.CONFIRMED).apply()
    }

    override fun dismissIntro() {
        preferences.edit().putBoolean("intro_dismissed", true).apply()
    }

    private fun appInfo() = Intent(
        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
        Uri.fromParts("package", context.packageName, null)
    )

    private fun start(intent: Intent) = context.startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))

    private fun tryStart(intent: Intent): Boolean = try {
        start(intent)
        true
    } catch (_: ActivityNotFoundException) {
        false
    } catch (_: SecurityException) {
        false
    }
}
