package com.gh.deck.battery

import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import com.gh.deck.pigeon.BatteryApi
import com.gh.deck.pigeon.BatteryApiError
import com.gh.deck.pigeon.PlatformBatteryHealth
import com.gh.deck.pigeon.PlatformBatteryPlug
import com.gh.deck.pigeon.PlatformBatterySnapshot
import com.gh.deck.pigeon.PlatformBatteryStatus

class BatteryApiImpl(private val context: Context) : BatteryApi {
    // A null receiver only returns the last sticky ACTION_BATTERY_CHANGED; nothing stays registered.
    override fun read(): PlatformBatterySnapshot {
        val intent = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            ?: throw BatteryApiError("unavailable", "No battery broadcast received yet")
        val plugged = intent.getIntExtra(BatteryManager.EXTRA_PLUGGED, -1)
        val status = intent.getIntExtra(BatteryManager.EXTRA_STATUS, BatteryManager.BATTERY_STATUS_UNKNOWN)
        // Asked only while charging, as the Dart side reads it (an unreported plug counts): it is another binder call.
        val isCharging = status == BatteryManager.BATTERY_STATUS_CHARGING && plugged != 0
        return PlatformBatterySnapshot(
            health = health(intent.getIntExtra(BatteryManager.EXTRA_HEALTH, BatteryManager.BATTERY_HEALTH_UNKNOWN)),
            plug = plug(plugged),
            status = status(status),
            temperatureCelsius = temperatureCelsius(intent.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, Int.MIN_VALUE)),
            chargeTimeRemainingMillis = if (isCharging) chargeTimeRemainingMillis() else null,
            level = level(intent.getIntExtra(BatteryManager.EXTRA_LEVEL, -1), intent.getIntExtra(BatteryManager.EXTRA_SCALE, 100)),
            isPresent = intent.getBooleanExtra(BatteryManager.EXTRA_PRESENT, true),
        )
    }

    // -1 when the system has too little data to tell.
    private fun chargeTimeRemainingMillis(): Long? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.P) return null
        val millis = context.getSystemService(BatteryManager::class.java)?.computeChargeTimeRemaining() ?: return null
        return if (millis < 0) null else millis
    }

    private fun health(value: Int): PlatformBatteryHealth = when (value) {
        BatteryManager.BATTERY_HEALTH_GOOD -> PlatformBatteryHealth.GOOD
        BatteryManager.BATTERY_HEALTH_OVERHEAT -> PlatformBatteryHealth.OVERHEAT
        BatteryManager.BATTERY_HEALTH_DEAD -> PlatformBatteryHealth.DEAD
        BatteryManager.BATTERY_HEALTH_OVER_VOLTAGE -> PlatformBatteryHealth.OVER_VOLTAGE
        BatteryManager.BATTERY_HEALTH_UNSPECIFIED_FAILURE -> PlatformBatteryHealth.FAILURE
        BatteryManager.BATTERY_HEALTH_COLD -> PlatformBatteryHealth.COLD
        else -> PlatformBatteryHealth.UNKNOWN
    }

    // Same integer maths and default scale as SettingsLib's getBatteryLevel, so the app shows the system's percent.
    private fun level(level: Int, scale: Int): Long? = if (level < 0 || scale <= 0) null else (level * 100 / scale).coerceIn(0, 100).toLong()

    // BATTERY_PLUGGED_DOCK is an API 33 constant inlined at compile time, so matching it is safe on older versions.
    private fun plug(value: Int): PlatformBatteryPlug = when (value) {
        0 -> PlatformBatteryPlug.NONE
        BatteryManager.BATTERY_PLUGGED_AC -> PlatformBatteryPlug.AC
        BatteryManager.BATTERY_PLUGGED_USB -> PlatformBatteryPlug.USB
        BatteryManager.BATTERY_PLUGGED_WIRELESS -> PlatformBatteryPlug.WIRELESS
        BatteryManager.BATTERY_PLUGGED_DOCK -> PlatformBatteryPlug.DOCK
        in 1..Int.MAX_VALUE -> PlatformBatteryPlug.OTHER
        else -> PlatformBatteryPlug.UNKNOWN
    }

    private fun status(value: Int): PlatformBatteryStatus = when (value) {
        BatteryManager.BATTERY_STATUS_CHARGING -> PlatformBatteryStatus.CHARGING
        BatteryManager.BATTERY_STATUS_DISCHARGING -> PlatformBatteryStatus.DISCHARGING
        BatteryManager.BATTERY_STATUS_FULL -> PlatformBatteryStatus.FULL
        BatteryManager.BATTERY_STATUS_NOT_CHARGING -> PlatformBatteryStatus.NOT_CHARGING
        else -> PlatformBatteryStatus.UNKNOWN
    }

    // EXTRA_TEMPERATURE is in tenths of a degree Celsius.
    private fun temperatureCelsius(tenths: Int): Double? = if (tenths == Int.MIN_VALUE) null else tenths / 10.0
}
