package com.gh.deck.apps

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import com.gh.deck.pigeon.AppsApi
import com.gh.deck.pigeon.PlatformApp
import java.io.ByteArrayOutputStream
import java.text.Collator

class AppsApiImpl(private val context: Context) : AppsApi {
    // Needs the LAUNCHER entry under <queries> in the manifest: without it Android 11+ hides most apps.
    override fun readApps(): List<PlatformApp> {
        val packageManager = context.packageManager
        return packageManager.queryIntentActivities(launcherIntent(), 0)
            .map { it.activityInfo }
            .filter { it.packageName != context.packageName }
            .map { PlatformApp(activityName = it.name, label = it.loadLabel(packageManager).toString(), packageName = it.packageName) }
            .sortedWith(compareBy(Collator.getInstance()) { it.label })
    }

    override fun readIcon(packageName: String, activityName: String, sizePx: Long): ByteArray {
        val size = sizePx.toInt()
        val icon = context.packageManager.getActivityIcon(ComponentName(packageName, activityName))
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        icon.setBounds(0, 0, size, size)
        icon.draw(Canvas(bitmap))
        return ByteArrayOutputStream().also { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }.toByteArray()
    }

    // The flags launchers use: an app already open comes back where it was. Started from the application context, so it needs a task of its own.
    override fun openApp(packageName: String, activityName: String) = context.startActivity(
        launcherIntent()
            .setComponent(ComponentName(packageName, activityName))
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED),
    )

    private fun launcherIntent() = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
}
