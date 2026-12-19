import Foundation
import StoreKit
import WidgetKit

/// Solar Glance Pro: an auto-renewable subscription (monthly or yearly, one
/// subscription group). StoreKit 2 only; nothing leaves the device but the
/// App Store's own calls.
@MainActor
final class ProStore: ObservableObject {
    /// Products in App Store Connect. The iPhone and Mac apps are separate
    /// records, so each has its own IDs (see docs/PRO.md).
    static let productIDs: [String] = {
        #if os(iOS)
        let prefix = "ua.com.mrigne.solarglance.pro"
        #else
        let prefix = "ua.com.mrigne.solarglance.mac.pro"
        #endif
        return ["\(prefix).monthly", "\(prefix).yearly"]
    }()

    @Published private(set) var isPro = ProAccess.isActive
    /// When the current period ends (nil: no subscription or not a store build).
    @Published private(set) var activeUntil: Date?

    /// nil = still loading; empty = the App Store returned nothing (offline, not set up).
    @Published private(set) var products: [Product]?

    private var updates: Task<Void, Never>?

    init() {
        guard ProAccess.requiresPurchase else { isPro = true; return }
        // Renewals, refunds, purchases on other devices, Ask to Buy approvals.
        updates = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let t) = result { await t.finish() }
                await self?.refresh()
            }
        }
        Task { await refresh() }
    }

    deinit { updates?.cancel() }

    func loadProducts() async {
        products = nil
        products = (try? await Product.products(for: Self.productIDs)) ?? []
    }

    /// Re-reads the current entitlement from StoreKit and caches it for the widgets.
    func refresh() async {
        guard ProAccess.requiresPurchase else { isPro = true; return }
        var until: Date?
        for await result in Transaction.currentEntitlements {
            guard case .verified(let t) = result,
                  Self.productIDs.contains(t.productID),
                  t.revocationDate == nil else { continue }
            let end = t.expirationDate ?? .distantFuture
            if until.map({ end > $0 }) ?? true { until = end }
        }
        let was = isPro
        ProAccess.cache(activeUntil: until)
        activeUntil = until
        isPro = ProAccess.isActive
        if was != isPro { WidgetCenter.shared.reloadAllTimelines() }
    }
}
