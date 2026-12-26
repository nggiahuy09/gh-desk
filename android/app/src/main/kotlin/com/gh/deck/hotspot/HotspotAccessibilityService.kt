package com.gh.deck.hotspot

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

// Taps the hotspot switch in system Settings when HotspotApiImpl asks. It can see the Settings app only from watch() to stopWatching(), and no other app ever.
class HotspotAccessibilityService : AccessibilityService() {
    private var tappedSwitch: AccessibilityNodeInfo? = null

    override fun onServiceConnected() {
        current = this
    }

    override fun onUnbind(intent: Intent?): Boolean {
        current = null
        return super.onUnbind(intent)
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) = Unit

    override fun onInterrupt() = Unit

    // Android shows a service only the windows of the packages it listens to.
    fun watch(settingsPackage: String) = listenTo(settingsPackage)

    fun stopWatching() {
        tappedSwitch = null
        listenTo(packageName)
    }

    // The hotspot switch comes first on its page on both AOSP and ColorOS, so no text has to match the phone's language.
    @Suppress("DEPRECATION")
    fun tapFirstSwitch(settingsPackage: String, isEnabled: Boolean): SwitchTap {
        val switch = rootInActiveWindow?.takeIf { it.packageName == settingsPackage }?.let(::firstCheckable)?.takeIf { it.className == SWITCH_CLASS } ?: return SwitchTap.NOT_FOUND
        if (switch.isChecked == isEnabled) return SwitchTap.ALREADY_SET
        if (!switch.isEnabled) return SwitchTap.LOCKED
        if (!click(switch)) return SwitchTap.NOT_FOUND
        tappedSwitch = switch
        return SwitchTap.SENT
    }

    // For a tap that did not change the hotspot: on an unknown ROM it may have hit another setting.
    @Suppress("DEPRECATION")
    fun undoTap(isEnabled: Boolean) {
        tappedSwitch?.takeIf { it.refresh() && it.isEnabled && it.isChecked == isEnabled }?.let(::click)
    }

    // False when nothing can be clicked. The action's own result is ignored: it is also false when Settings answers late but still taps.
    private fun click(switch: AccessibilityNodeInfo): Boolean {
        val target = generateSequence(switch) { it.parent }.firstOrNull { it.isClickable } ?: return false
        target.performAction(AccessibilityNodeInfo.ACTION_CLICK)
        return true
    }

    private fun listenTo(watchedPackage: String) {
        serviceInfo = serviceInfo?.apply { packageNames = arrayOf(watchedPackage) } ?: return
    }

    // Any kind of control, so that a hotspot control of an unknown kind is not skipped for a switch below it.
    private fun firstCheckable(node: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        if (node.isCheckable && node.isVisibleToUser) return node
        for (index in 0 until node.childCount) {
            node.getChild(index)?.let(::firstCheckable)?.let { return it }
        }
        return null
    }

    companion object {
        private const val SWITCH_CLASS = "android.widget.Switch"

        // Null while the user has not switched the service on, or Android has not started it yet.
        var current: HotspotAccessibilityService? = null
            private set
    }
}

enum class SwitchTap {
    NOT_FOUND,

    // There, but Settings does not let anyone switch it, as Android 16 and older do with Data Saver on.
    LOCKED,

    // Shows the wanted state, so a tap would undo it; the page may also not have loaded the real state yet.
    ALREADY_SET,
    SENT,
}
