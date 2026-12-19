import SwiftUI

@main
struct DeyeMonitorApp: App {
    @StateObject private var store = MonitorStore()

    init() { ScreenshotMode.runIfRequested() }

    var body: some Scene {
        MenuBarExtra {
            MonitorMenuView()
                .environmentObject(store)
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
            CloudSetupView(connected: store.cloud,
                           onConnected: { store.cloudConnected($0, $1) },
                           onDisconnect: { store.disconnectCloud() })
                .formStyle(.grouped)
                .frame(minWidth: 460, minHeight: 520)
        }
        .windowResizability(.contentSize)
    }
}
