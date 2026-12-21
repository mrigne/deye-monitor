import SwiftUI

@main
struct DeyeMonitorApp: App {
    @StateObject private var store = MonitorStore()
    @StateObject private var pro = ProStore()

    init() { ScreenshotMode.runIfRequested() }

    var body: some Scene {
        MenuBarExtra {
            MonitorMenuView()
                .environmentObject(store)
                .environmentObject(pro)
                .onChange(of: pro.isPro) { _, _ in store.restart() }
        } label: {
            Image(nsImage: store.menuBarImage)
        }
        .menuBarExtraStyle(.window)

        Window("\(AppInfo.name) Parameters", id: "parameters") {
            ParametersView()
                .environmentObject(store)
        }
        .defaultSize(width: 560, height: 620)

        Window("Deye Cloud", id: "cloud") {
            ProCloudGate()
                .environmentObject(store)
                .environmentObject(pro)
                .formStyle(.grouped)
                // Tall enough for the Pro screen: below this the store's Subscribe/Restore bar covers the plans.
                .frame(minWidth: 520, idealWidth: 560, minHeight: 820, idealHeight: 840)
        }
        .defaultSize(width: 560, height: 840)
        .windowResizability(.contentMinSize)
    }
}
