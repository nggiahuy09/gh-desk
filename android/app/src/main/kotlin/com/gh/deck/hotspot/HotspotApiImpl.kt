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

    override fun isEnabled(callback: (Result<Boolean>) -> Unit) = readEnabled {
        callback(if (it == null) Result.failure(stateUnknown()) else Result.success(it))
    }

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
        readEnabled {
            when (it) {
                null -> finish(Result.failure(stateUnknown()))
                isEnabled -> finish(Result.success(Unit))
                else -> openPage(isEnabled, finish)
            }
        }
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
            SystemClock.elapsedRealtime() >= deadline -> finish(failure("serviceNotRunning", "The accessibility service is on but has not started"))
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

    // Reads the state again before each try, since the hotspot may have been switched elsewhere meanwhile.
    private fun tapWhenReady(isEnabled: Boolean, settingsPackage: String, deadline: Long, finish: (Result<Unit>) -> Unit): Unit = readEnabled {
        if (it == isEnabled) return@readEnabled finish(Result.success(Unit))
        val tap = HotspotAccessibilityService.current?.tapFirstSwitch(settingsPackage, isEnabled) ?: SwitchTap.NOT_FOUND
        when {
            tap == SwitchTap.SENT -> waitForState(isEnabled, deadlineIn(SWITCH_TIMEOUT_MILLIS), finish)
            SystemClock.elapsedRealtime() < deadline -> handler.postDelayed({ tapWhenReady(isEnabled, settingsPackage, deadline, finish) }, POLL_MILLIS)
            tap == SwitchTap.ALREADY_SET -> waitForState(isEnabled, deadlineIn(SWITCH_TIMEOUT_MILLIS), finish)
            tap == SwitchTap.LOCKED -> finish(failure("switchLocked", "Settings does not let the hotspot be switched now"))
            else -> finish(failure("pageTimeout", "No hotspot switch showed in time"))
        }
    }

    // Tapped only once: a second tap on a slow switch would undo the first.
    private fun waitForState(isEnabled: Boolean, deadline: Long, finish: (Result<Unit>) -> Unit): Unit = readEnabled {
        when {
            it == isEnabled -> finish(Result.success(Unit))
            SystemClock.elapsedRealtime() >= deadline && it == null -> finish(Result.failure(stateUnknown()))
            SystemClock.elapsedRealtime() >= deadline -> {
                HotspotAccessibilityService.current?.undoTap(isEnabled)
                finish(failure("notChanged", "The hotspot did not change after the tap"))
            }
            else -> handler.postDelayed({ waitForState(isEnabled, deadline, finish) }, POLL_MILLIS)
        }
    }

    private fun returnToApp() {
        context.packageManager.getLaunchIntentForPackage(context.packageName)?.let { context.startActivity(it.addFlags(Intent.FLAG_ACTIVITY_NO_ANIMATION)) }
    }

    // Null when Android does not answer.
    private fun readEnabled(onResult: (Boolean?) -> Unit) {
        val tethering = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) context.getSystemService(TetheringManager::class.java) else null
        if (tethering == null) onResult(isEnabledByBroadcast()) else readTethered(tethering, onResult)
    }

    // Android calls back once with what is shared now, then on every change; only the first is needed.
    @RequiresApi(Build.VERSION_CODES.BAKLAVA)
    private fun readTethered(tethering: TetheringManager, onResult: (Boolean?) -> Unit) {
        val callback = object : TetheringManager.TetheringEventCallback {
            private var isAnswered = false

            override fun onTetheredInterfacesChanged(interfaces: Set<TetheringInterface>) =
                answer(interfaces.any { it.type == TetheringManager.TETHERING_WIFI })

            fun answer(isEnabled: Boolean?) {
                if (isAnswered) return
                isAnswered = true
                try {
                    tethering.unregisterTetheringEventCallback(this)
                } catch (_: IllegalStateException) {
                    // Android's tethering service is gone, and the callback with it.
                }
                onResult(isEnabled)
            }
        }
        try {
            tethering.registerTetheringEventCallback(context.mainExecutor, callback)
        } catch (_: IllegalStateException) {
            return onResult(null)
        }
        handler.postDelayed({ callback.answer(null) }, STATE_TIMEOUT_MILLIS)
    }

    // Before Android 16 there is no public API; Android keeps the shared interfaces in this sticky broadcast, without the local-only ones apps open to send files.
    // It names them without their kind, so any that is not of another kind is Wi-Fi.
    private fun isEnabledByBroadcast(): Boolean {
        val state = context.registerReceiver(null, IntentFilter(TETHER_STATE_ACTION)) ?: return false
        val names = state.getStringArrayListExtra(TETHERED_EXTRA) ?: state.getStringArrayListExtra(TETHERED_EXTRA_ANDROID_7)
        return names.orEmpty().any { name -> OTHER_INTERFACES.none(name::startsWith) }
    }

    private fun deadlineIn(millis: Long) = SystemClock.elapsedRealtime() + millis

    private fun stateUnknown() = HotspotApiError("stateUnknown", "Android did not say whether the hotspot is on")

    private fun failure(code: String, message: String?): Result<Unit> = Result.failure(HotspotApiError(code, message))

    private companion object {
        const val HOTSPOT_PAGE_ACTION = "com.android.settings.WIFI_TETHER_SETTINGS"
        const val TETHER_STATE_ACTION = "android.net.conn.TETHER_STATE_CHANGED"
        const val TETHERED_EXTRA = "tetherArray"
        const val TETHERED_EXTRA_ANDROID_7 = "activeArray"
        val OTHER_INTERFACES = listOf("usb", "rndis", "ncm", "bt-pan", "eth", "p2p", "wigig")
        const val POLL_MILLIS = 200L
        const val STATE_TIMEOUT_MILLIS = 2000L
        const val SERVICE_TIMEOUT_MILLIS = 3000L
        const val PAGE_TIMEOUT_MILLIS = 6000L
        const val SWITCH_TIMEOUT_MILLIS = 10000L
    }
}
