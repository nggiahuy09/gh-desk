package com.gh.deck.network

import android.app.AppOpsManager
import android.app.usage.NetworkStatsManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.TrafficStats
import android.net.Uri
import android.os.Build
import android.os.Process
import android.os.SystemClock
import android.provider.Settings
import androidx.annotation.RequiresApi
import com.gh.deck.pigeon.NetworkApi
import com.gh.deck.pigeon.NetworkApiError
import com.gh.deck.pigeon.PlatformDataUsage
import com.gh.deck.pigeon.PlatformInterfaceCounters
import com.gh.deck.pigeon.PlatformTrafficCounters

class NetworkApiImpl(private val context: Context) : NetworkApi {
    override fun readCounters(): PlatformTrafficCounters = PlatformTrafficCounters(
        interfaces = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) connectedInterfaces() else allTraffic(),
        elapsedMillis = SystemClock.elapsedRealtime(),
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

    // A null subscriber id covers every SIM, since Android 9; before that it matches none and reads as 0.
    @Suppress("DEPRECATION")
    override fun readMobileUsage(fromMillis: Long, toMillis: Long): PlatformDataUsage {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) throw NetworkApiError("unavailable", "Mobile data usage needs Android 9")
        val stats = context.getSystemService(NetworkStatsManager::class.java)
            ?: throw NetworkApiError("unavailable", "No network statistics on this device")
        val bucket = try {
            stats.querySummaryForDevice(ConnectivityManager.TYPE_MOBILE, null, fromMillis, toMillis)
        } catch (error: SecurityException) {
            throw NetworkApiError("usageAccessDenied", error.message)
        } ?: throw NetworkApiError("unavailable", "Network statistics could not be read")
        return PlatformDataUsage(rxBytes = bucket.rxBytes, txBytes = bucket.txBytes)
    }

    @RequiresApi(Build.VERSION_CODES.S)
    private fun connectedInterfaces(): List<PlatformInterfaceCounters> {
        val connectivity = context.getSystemService(ConnectivityManager::class.java) ?: return emptyList()
        @Suppress("DEPRECATION")
        return connectivity.allNetworks.mapNotNull { network ->
            val capabilities = connectivity.getNetworkCapabilities(network) ?: return@mapNotNull null
            val isInternet = capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            if (!isInternet || !capabilities.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)) return@mapNotNull null
            val name = connectivity.getLinkProperties(network)?.interfaceName ?: return@mapNotNull null
            counters(name, capabilities.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR), TrafficStats.getRxBytes(name), TrafficStats.getTxBytes(name))
        }.distinctBy { it.name }
    }

    // Android 11 and older only give sums over every interface, so a VPN's traffic counts twice under "other".
    private fun allTraffic(): List<PlatformInterfaceCounters> {
        val mobileRx = TrafficStats.getMobileRxBytes()
        val mobileTx = TrafficStats.getMobileTxBytes()
        return listOfNotNull(
            counters("mobile", true, mobileRx, mobileTx),
            counters("other", false, TrafficStats.getTotalRxBytes() - mobileRx, TrafficStats.getTotalTxBytes() - mobileTx),
        )
    }

    // Null when Android does not count the interface (TrafficStats.UNSUPPORTED is -1).
    private fun counters(name: String, isMobile: Boolean, rxBytes: Long, txBytes: Long): PlatformInterfaceCounters? =
        if (rxBytes < 0 || txBytes < 0) null else PlatformInterfaceCounters(name = name, rxBytes = rxBytes, txBytes = txBytes, isMobile = isMobile)
}
