package com.gh.deck.hotspot

import android.accessibilityservice.AccessibilityService
import android.content.Intent
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

// Taps the hotspot switch in system Settings when HotspotApiImpl asks. It can see the Settings app only from watch() to stopWatching(), and no other app ever.
class HotspotAccessibilityService : AccessibilityService() {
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

    fun stopWatching() = listenTo(packageName)

    // The hotspot switch comes first on its page on both AOSP and ColorOS, so no text has to match the phone's language.
    // False while the page or its switch is not ready.
    fun tapFirstSwitch(settingsPackage: String): Boolean {
        val root = rootInActiveWindow?.takeIf { it.packageName == settingsPackage } ?: return false
        val switch = firstSwitch(root)?.takeIf { it.isEnabled } ?: return false
        return generateSequence(switch) { it.parent }.firstOrNull { it.isClickable }?.performAction(AccessibilityNodeInfo.ACTION_CLICK) == true
    }

    private fun listenTo(watchedPackage: String) {
        serviceInfo = serviceInfo?.apply { packageNames = arrayOf(watchedPackage) } ?: return
    }

    private fun firstSwitch(node: AccessibilityNodeInfo): AccessibilityNodeInfo? {
        if (node.className == SWITCH_CLASS && node.isVisibleToUser) return node
        for (index in 0 until node.childCount) {
            node.getChild(index)?.let(::firstSwitch)?.let { return it }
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
