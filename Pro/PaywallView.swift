import SwiftUI
import StoreKit

/// Apple's own subscription screen (prices, trial, renewal terms, restore)
/// with our feature list on top.
struct PaywallView: View {
    @EnvironmentObject var pro: ProStore

    static let privacyURL = URL(string: "https://github.com/mrigne/deye-monitor/blob/main/docs/PRIVACY.md")!
    static let termsURL = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!

    var body: some View {
        Group {
            if let products = pro.products, products.isEmpty {
                unavailable
            } else if pro.products == nil {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                store
            }
        }
        .task { if pro.products?.isEmpty ?? true { await pro.loadProducts() } }
    }

    /// Without this the store view spins forever when the App Store can't be reached.
    private var unavailable: some View {
        VStack(spacing: 12) {
            Image(systemName: "wifi.exclamationmark").font(.largeTitle).foregroundStyle(.secondary)
            Text("\(AppInfo.name) Pro").font(.title2.bold())
            Text("Couldn't load subscription options from the App Store. Check your internet connection and try again.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary)
            Button("Try again") { Task { await pro.loadProducts() } }
                .buttonStyle(.borderedProminent)
            Button("Restore purchases") { Task { try? await AppStore.sync(); await pro.refresh() } }
                .font(.footnote)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var store: some View {
        SubscriptionStoreView(productIDs: ProStore.productIDs) {
            VStack(spacing: 14) {
                Image(systemName: "sun.max.circle.fill")
                    .font(.system(size: 54))
                    .foregroundStyle(.yellow, .orange.opacity(0.25))
                Text(verbatim: "\(AppInfo.name) Pro").font(.title.bold())
                VStack(alignment: .leading, spacing: 10) {
                    feature("globe", String(localized: "Your inverter from anywhere"),
                            String(localized: "Solar, battery, load and grid through Deye Cloud when you're away from home."))
                    feature("rectangle.on.rectangle", String(localized: "Widgets everywhere"), Self.widgetsText)
                    feature("powerplug", String(localized: "Outage at a glance"),
                            String(localized: "See whether the grid is on at home and how full the battery is, wherever you are."))
                    feature("heart", String(localized: "Supports development"),
                            String(localized: "New Pro features come to your subscription as they ship."))
                }
                .padding(.horizontal)
            }
            .padding(.vertical)
        }
        .subscriptionStoreControlStyle(.prominentPicker)
        .storeButton(.visible, for: .restorePurchases)
        .storeButton(.hidden, for: .cancellation)   // our sheets already have Done / Close
        .subscriptionStorePolicyDestination(url: Self.privacyURL, for: .privacyPolicy)
        .subscriptionStorePolicyDestination(url: Self.termsURL, for: .termsOfService)
        .onInAppPurchaseCompletion { _, _ in await pro.refresh() }
        // The store view resolves text with the storefront's locale; keep it in the app's language.
        .environment(\.locale, Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en"))
    }

    #if os(macOS)
    private static let widgetsText = String(localized: "The menu bar and your desktop widgets keep updating away from home.")
    #else
    private static let widgetsText = String(localized: "Home and Lock Screen widgets keep updating off your home Wi‑Fi.")
    #endif

    /// Takes already-localized text: inside the store view SwiftUI would look keys up in the storefront's language.
    private func feature(_ symbol: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).font(.title3).foregroundStyle(.tint).frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline)
                Text(text).font(.callout).foregroundStyle(.secondary)
            }
        }
    }
}

/// Deye Cloud setup when Pro is active; the paywall otherwise.
struct ProCloudGate: View {
    @EnvironmentObject var pro: ProStore
    @EnvironmentObject var store: MonitorStore

    var body: some View {
        if pro.isPro {
            CloudSetupView(connected: store.cloud,
                           onConnected: { store.cloudConnected($0, $1) },
                           onDisconnect: { store.disconnectCloud() })
        } else {
            VStack(spacing: 0) {
                PaywallView()
                if store.cloud != nil {
                    // Subscription ended: let them remove the stored cloud login.
                    Button("Disconnect Deye Cloud", role: .destructive) { store.disconnectCloud() }
                        .font(.footnote)
                        .padding(.bottom, 8)
                }
            }
        }
    }
}
