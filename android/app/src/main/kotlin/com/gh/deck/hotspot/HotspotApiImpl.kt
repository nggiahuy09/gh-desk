package com.gh.deck.hotspot

import android.accessibilityservice.AccessibilityServiceInfo
import android.app.KeyguardManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.net.TetheringInterface
import android.net.TetheringManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.provider.Settings
import android.view.accessibility.AccessibilityManager
import androidx.annotation.RequiresApi
import com.gh.deck.pigeon.HotspotApi
import com.gh.deck.pigeon.HotspotApiError

class HotspotApiImpl(private val context: Context) : HotspotApi {
    private val handler = Handler(Looper.getMainLooper())
    private var isBusy = false

    override fun isEnabled(callback: (Result<Boolean>) -> Unit) = readEnabled { callback(Result.success(it)) }

    override fun hasControlAccess(): Boolean =
        context.getSystemService(AccessibilityManager::class.java)
            ?.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
            ?.any { it.resolveInfo.serviceInfo.packageName == context.packageName } == true

    override fun openControlAccessSettings() =
        context.startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))

    override fun turnOn(callback: (Result<Unit>) -> Unit) = switchTo(true, callback)

    override fun turnOff(callback: (Result<Unit>) -> Unit) = switchTo(false, callback)

    private fun switchTo(isEnabled: Boolean, callback: (Result<Unit>) -> Unit) {
        if (isBusy) return callback(failure("busy", "The hotspot is already being switched"))
        isBusy = true
        val finish = { result: Result<Unit> ->
            isBusy = false
            callback(result)
        }
        readEnabled { if (it == isEnabled) finish(Result.success(Unit)) else openPage(isEnabled, finish) }
    }

    private fun openPage(isEnabled: Boolean, finish: (Result<Unit>) -> Unit) {
        if (!hasControlAccess()) return finish(failure("accessDenied", "The accessibility service is off"))
        if (context.getSystemService(KeyguardManager::class.java)?.isKeyguardLocked == true) return finish(failure("phoneLocked", "Settings cannot open over the lock screen"))
        val page = Intent(HOTSPOT_PAGE_ACTION).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK or Intent.FLAG_ACTIVITY_NO_ANIMATION)
        val settingsPackage = page.resolveActivity(context.packageManager)?.packageName ?: return finish(failure("unavailable", "This phone has no hotspot page"))
        whenServiceRuns(deadlineIn(SERVICE_TIMEOUT_MILLIS), finish) { tapOnPage(isEnabled, page, settingsPackage, it, finish) }
    }

    // Right after the app starts, Android can take a moment to start a service the user has allowed.
    private fun whenServiceRuns(deadline: Long, finish: (Result<Unit>) -> Unit, onService: (HotspotAccessibilityService) -> Unit) {
        val service = HotspotAccessibilityService.current
        when {
            service != null -> onService(service)
            SystemClock.elapsedRealtime() >= deadline -> finish(failure("accessDenied", "The accessibility service is not running"))
            else -> handler.postDelayed({ whenServiceRuns(deadline, finish, onService) }, POLL_MILLIS)
        }
    }

    private fun tapOnPage(isEnabled: Boolean, page: Intent, settingsPackage: String, service: HotspotAccessibilityService, finish: (Result<Unit>) -> Unit) {
        service.watch(settingsPackage)
        val leave = { result: Result<Unit> ->
            service.stopWatching()
            finish(result)
        }
        try {
            context.startActivity(page)
        } catch (error: ActivityNotFoundException) {
            return leave(failure("unavailable", error.message))
        } catch (error: SecurityException) {
            return leave(failure("unavailable", error.message))
        }
        tapWhenReady(isEnabled, settingsPackage, deadlineIn(PAGE_TIMEOUT_MILLIS)) {
            returnToApp()
            leave(it)
        }
    }

    private fun tapWhenReady(isEnabled: Boolean, settingsPackage: String, deadline: Long, finish: (Result<Unit>) -> Unit) {
        when {
            HotspotAccessibilityService.current?.tapFirstSwitch(settingsPackage) == true -> waitForState(isEnabled, deadlineIn(SWITCH_TIMEOUT_MILLIS), finish)
            SystemClock.elapsedRealtime() >= deadline -> finish(failure("unavailable", "No hotspot switch was found"))
            else -> handler.postDelayed({ tapWhenReady(isEnabled, settingsPackage, deadline, finish) }, POLL_MILLIS)
        }
    }

    // Tapped only once: a second tap on a slow switch would undo the first.
    private fun waitForState(isEnabled: Boolean, deadline: Long, finish: (Result<Unit>) -> Unit): Unit = readEnabled {
        when {
            it == isEnabled -> finish(Result.success(Unit))
            SystemClock.elapsedRealtime() >= deadline -> finish(failure("notChanged", "The hotspot did not change after the tap"))
            else -> handler.postDelayed({ waitForState(isEnabled, deadline, finish) }, POLL_MILLIS)
        }
    }

    private fun returnToApp() {
        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let { context.startActivity(it.addFlags(Intent.FLAG_ACTIVITY_NO_ANIMATION)) }
    }

    private fun readEnabled(onResult: (Boolean) -> Unit) {
        val tethering = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) context.getSystemService(TetheringManager::class.java) else null
        if (tethering == null) onResult(isEnabledByBroadcast()) else readTethered(tethering, onResult)
    }

    // Android calls back once with what is shared now, then on every change; only the first is needed.
    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    private fun readTethered(tethering: TetheringManager, onResult: (Boolean) -> Unit) {
        val callback = object : TetheringManager.TetheringEventCallback {
            private var isAnswered = false

            override fun onTetheredInterfacesChanged(interfaces: Set<TetheringInterface>) {
                if (isAnswered) return
                isAnswered = true
                tethering.unregisterTetheringEventCallback(this)
                onResult(interfaces.any { it.type == TetheringManager.TETHERING_WIFI })
            }
        }
        tethering.registerTetheringEventCallback(context.mainExecutor, callback)
    }

    // Before Android 16 there is no public API; Android keeps the last state in this sticky broadcast, and none means never switched on.
    private fun isEnabledByBroadcast(): Boolean =
        context.registerReceiver(null, IntentFilter(AP_STATE_ACTION))?.getIntExtra(AP_STATE_EXTRA, 0) == AP_STATE_ENABLED

    private fun deadlineIn(millis: Long) = SystemClock.elapsedRealtime() + millis

    private fun failure(code: String, message: String?): Result<Unit> = Result.failure(HotspotApiError(code, message))

    private companion object {
        const val HOTSPOT_PAGE_ACTION = "com.android.settings.WIFI_TETHER_SETTINGS"
        const val AP_STATE_ACTION = "android.net.wifi.WIFI_AP_STATE_CHANGED"
        const val AP_STATE_EXTRA = "wifi_state"
        const val AP_STATE_ENABLED = 13
        const val POLL_MILLIS = 200L
        const val SERVICE_TIMEOUT_MILLIS = 3000L
        const val PAGE_TIMEOUT_MILLIS = 6000L
        const val SWITCH_TIMEOUT_MILLIS = 10000L
    }
}
