package com.gh.deck.network

import android.app.AppOpsManager
import android.app.usage.NetworkStatsManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.TrafficStats
import android.net.Uri
import android.os.Build
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import com.gh.deck.pigeon.NetworkApi
import com.gh.deck.pigeon.NetworkApiError
import com.gh.deck.pigeon.PlatformDataUsage
import com.gh.deck.pigeon.PlatformTrafficCounters

class NetworkApiImpl(private val context: Context) : NetworkApi {
    override fun readCounters(): PlatformTrafficCounters = PlatformTrafficCounters(
        elapsedMillis = SystemClock.elapsedRealtime(),
        totalRxBytes = counter(TrafficStats.getTotalRxBytes()),
        totalTxBytes = counter(TrafficStats.getTotalTxBytes()),
        mobileRxBytes = counter(TrafficStats.getMobileRxBytes()),
        mobileTxBytes = counter(TrafficStats.getMobileTxBytes()),
    )

    override fun hasUsageAccess(): Boolean {
        val appOps = context.getSystemService(AppOpsManager::class.java) ?: return false
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            appOps.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        } else {
            @Suppress("DEPRECATION")
            appOps.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), context.packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    // Not every version and ROM opens the app's own screen, so the list of apps is the fallback.
    override fun openUsageAccessSettings() {
        val list = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            context.startActivity(Intent(list).setData(Uri.fromParts("package", context.packageName, null)))
        } catch (_: ActivityNotFoundException) {
            context.startActivity(list)
        }
    }

    // A null subscriber id covers every SIM; since Android 10 apps cannot read the id of one.
    @Suppress("DEPRECATION")
    override fun readMobileUsage(fromMillis: Long, toMillis: Long): PlatformDataUsage {
        val stats = context.getSystemService(NetworkStatsManager::class.java)
            ?: throw NetworkApiError("unavailable", "No network statistics on this device")
        val bucket = try {
            stats.querySummaryForDevice(ConnectivityManager.TYPE_MOBILE, null, fromMillis, toMillis)
        } catch (error: SecurityException) {
            throw NetworkApiError("usageAccessDenied", error.message)
        } ?: throw NetworkApiError("unavailable", "Network statistics could not be read")
        return PlatformDataUsage(rxBytes = bucket.rxBytes, txBytes = bucket.txBytes)
    }

    private fun counter(bytes: Long): Long? = if (bytes == TrafficStats.UNSUPPORTED.toLong()) null else bytes
}
