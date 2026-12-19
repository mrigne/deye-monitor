import Foundation

/// Whether Solar Glance Pro is unlocked. The app checks the subscription with
/// StoreKit (see Pro/ProStore.swift) and caches the result here, in the shared
/// defaults, so the widgets can read it without StoreKit.
enum ProAccess {
    /// App Store builds (iPhone, Mac App Store) sell Pro. The Developer ID .pkg
    /// has no App Store receipt, so everything stays included there.
    static var requiresPurchase: Bool {
        #if os(iOS) || MAS
        return true
        #else
        return false
        #endif
    }

    /// A renewal can reach the device a little after the old period ends.
    static let grace: TimeInterval = 3 * 24 * 3600

    private static let key = "ProActiveUntil"

    static var isActive: Bool {
        guard requiresPurchase else { return true }
        guard let until = SharedSettings.defaults.object(forKey: key) as? Date else { return false }
        return until.addingTimeInterval(grace) > Date()
    }

    /// nil = no active subscription.
    static func cache(activeUntil: Date?) {
        if let activeUntil { SharedSettings.defaults.set(activeUntil, forKey: key) }
        else { SharedSettings.defaults.removeObject(forKey: key) }
    }
}
